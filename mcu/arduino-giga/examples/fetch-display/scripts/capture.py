#!/usr/bin/env python3
"""Read the static RGB565 framebuffer through the M4 capture monitor."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import struct
import sys
import time

CHUNK = 1024
FRAME = 768000
HEADER = struct.Struct("<4sIII")
WORD = struct.Struct("<I")
ASSET = Path(__file__).resolve().parents[1] / "assets" / "logo.rgb565"


def fnv1a(data):
    value = 0x811C9DC5
    for byte in data:
        value = ((value ^ byte) * 0x01000193) & 0xFFFFFFFF
    return value


def read_exact(port, size, timeout):
    deadline = time.monotonic() + timeout
    result = bytearray()
    while len(result) < size:
        if time.monotonic() >= deadline:
            raise TimeoutError(f"received {len(result)}/{size} bytes")
        result.extend(port.read(size - len(result)))
    return bytes(result)


def command(port, byte):
    if port.write(byte) != len(byte):
        raise OSError("incomplete command write")


def capture(port, timeout=5.0):
    command(port, b"S")
    magic, width, height, size = HEADER.unpack(
        read_exact(port, HEADER.size, timeout)
    )
    if magic != b"GFB1" or (width, height) not in ((480, 800), (800, 480)):
        raise ValueError(f"invalid capture header: {magic!r}, {width}x{height}")
    if size != FRAME or size != width * height * 2:
        raise ValueError(f"invalid framebuffer length: {size}")
    pixels = bytearray()
    for offset in range(0, size, CHUNK):
        command(port, b"N")
        packet = read_exact(port, CHUNK + WORD.size, timeout)
        block = packet[:CHUNK]
        checksum, = WORD.unpack_from(packet, CHUNK)
        if fnv1a(block) != checksum:
            raise ValueError(f"M4 checksum mismatch at offset {offset}")
        pixels.extend(block)
    return width, height, bytes(pixels)


def expected_logo(asset, width, height):
    if len(asset) != 400 * 400 * 2:
        raise ValueError("invalid RGB565 logo asset")
    if (width, height) not in ((480, 800), (800, 480)):
        raise ValueError("unsupported display geometry")
    result = bytearray(width * height * 2)
    left, top = (width - 400) // 2, (height - 400) // 2
    for y in range(400):
        for x in range(400):
            sx, sy = (y, 399 - x) if width == 480 else (x, y)
            source = (sy * 400 + sx) * 2
            dest = ((top + y) * width + left + x) * 2
            result[dest:dest + 2] = asset[source:source + 2]
    return bytes(result)


def pixel_differences(actual, expected):
    if len(actual) != len(expected) or len(actual) % 2:
        raise ValueError("framebuffer lengths differ")
    return sum(a != b for a, b in zip(
        struct.iter_unpack("<H", actual), struct.iter_unpack("<H", expected)
    ))


def write_png(path, width, height, pixels):
    from PIL import Image
    rgb = bytearray()
    for (value,) in struct.iter_unpack("<H", pixels):
        r, g, b = value >> 11, (value >> 5) & 63, value & 31
        rgb.extend(((r << 3) | (r >> 2),
                    (g << 2) | (g >> 4), (b << 3) | (b >> 2)))
    Image.frombytes("RGB", (width, height), bytes(rgb)).save(path)


def analyze_pixels(actual, expected, width, height):
    """Report exact pixel differences and byte-lane/neighbor statistics."""
    if width <= 0 or height <= 0 or len(actual) != width * height * 2:
        raise ValueError("invalid framebuffer geometry or length")
    if len(actual) != len(expected):
        raise ValueError("framebuffer lengths differ")
    a = tuple(v for (v,) in struct.iter_unpack("<H", actual))
    e = tuple(v for (v,) in struct.iter_unpack("<H", expected))
    diff = [i for i, (x, y) in enumerate(zip(a, e)) if x != y]
    changed = [i for i, (x, y) in enumerate(zip(actual, expected)) if x != y]
    n = len(diff)

    def histogram(values):
        return dict(sorted(Counter(values).items()))

    def match_count(dx, dy):
        return sum(
            0 <= i % width + dx < width and 0 <= i // width + dy < height
            and a[i] == e[i + dy * width + dx] for i in diff
        )

    neighbors = []
    for dx, dy in ((0, -2), (0, -1), (-2, 0), (-1, 0),
                   (1, 0), (2, 0), (0, 1), (0, 2)):
        count = match_count(dx, dy)
        neighbors.append({"dx": dx, "dy": dy, "count": count,
                          "percent": 100 * count / n if n else 0.0})
    byte_neighbors = []
    for delta in range(-32, 33):
        if not changed or delta == 0:
            continue
        count = sum(
            0 <= i + delta < len(expected)
            and i // (width * 2) == (i + delta) // (width * 2)
            and actual[i] == expected[i + delta] for i in changed
        )
        byte_neighbors.append({"delta": delta, "count": count,
                               "percent": 100 * count / len(changed)})
    byte_neighbors.sort(key=lambda r: (-r["count"], abs(r["delta"]), r["delta"]))
    xs = [i % width for i in diff]
    ys = [i // width for i in diff]
    return {
        "schema_version": 1,
        "width": width, "height": height, "pixel_format": "RGB565_LE",
        "status": "FAIL" if n else "PASS",
        "total_pixels": width * height, "different_pixels": n,
        "different_percent": 100 * n / (width * height),
        "actual_sha256": hashlib.sha256(actual).hexdigest(),
        "expected_sha256": hashlib.sha256(expected).hexdigest(),
        "bounding_box": ({"x_min": min(xs), "x_max": max(xs),
                          "y_min": min(ys), "y_max": max(ys)} if n else None),
        "actual_black_expected_nonblack": sum(a[i] == 0 for i in diff),
        "actual_nonblack_expected_black": sum(e[i] == 0 for i in diff),
        "different_bytes": len(changed),
        "low_byte_only": sum((a[i] ^ e[i]) <= 0xff for i in diff),
        "high_byte_only": sum(((a[i] ^ e[i]) & 0xff) == 0 for i in diff),
        "both_bytes": sum(bool((a[i] ^ e[i]) & 0xff)
                          and bool((a[i] ^ e[i]) & 0xff00) for i in diff),
        "x_mod4": histogram(x % 4 for x in xs),
        "y_mod4": histogram(y % 4 for y in ys),
        "byte_offset_mod8": histogram(i % 8 for i in changed),
        "byte_offset_mod32": histogram(i % 32 for i in changed),
        "byte_offset_mod64": histogram(i % 64 for i in changed),
        "pixel_xor": [{"value": value, "count": count} for value, count in
                      Counter(f"0x{a[i] ^ e[i]:04X}" for i in diff).most_common(20)],
        "pixel_neighbor_matches": neighbors,
        "byte_neighbor_matches": byte_neighbors,
        "first_differences": [
            {"x": i % width, "y": i // width, "byte_offset": i * 2,
             "expected": f"0x{e[i]:04X}", "actual": f"0x{a[i]:04X}"}
            for i in diff[:20]
        ],
    }


def print_analysis(report):
    if not report["different_pixels"]:
        return
    print(f"Bounding box: {report['bounding_box']}")
    print(f"Changed bytes: {report['different_bytes']} "
          f"(low only={report['low_byte_only']}, "
          f"high only={report['high_byte_only']}, both={report['both_bytes']})")
    for key in ("x_mod4", "y_mod4", "byte_offset_mod8", "byte_offset_mod32",
                "byte_offset_mod64"):
        print(f"{key}: {report[key]}")
    print("Black -> nonblack:", report["actual_nonblack_expected_black"])
    print("Nonblack -> black:", report["actual_black_expected_nonblack"])
    print("Matching neighboring pixels:")
    for row in report["pixel_neighbor_matches"]:
        print(f"  dx={row['dx']:+d} dy={row['dy']:+d}: "
              f"{row['count']} ({row['percent']:.2f}%)")
    print("Top nearby reference byte matches (not proof of aliasing):")
    for row in report["byte_neighbor_matches"][:10]:
        print(f"  delta={row['delta']:+d}: {row['count']} ({row['percent']:.2f}%)")
    print("Most frequent XOR differences:")
    for row in report["pixel_xor"]:
        print(f"  {row['value']}: {row['count']}")
    print("First different pixels:")
    for row in report["first_differences"]:
        print(f"  x={row['x']} y={row['y']} offset={row['byte_offset']} "
              f"expected={row['expected']} actual={row['actual']}")


def write_difference_png(path, width, height, actual, expected):
    from PIL import Image
    image = bytearray(width * height * 3)
    for i in range(width * height):
        if actual[i*2:i*2+2] != expected[i*2:i*2+2]:
            image[i*3] = 255
    Image.frombytes("RGB", (width, height), bytes(image)).save(path)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--port", help="e.g. /dev/ttyACM0")
    source.add_argument("--input-raw", type=Path,
                        help="analyze a previous RGB565 capture, no USB access")
    parser.add_argument("--width", type=int, default=480,
                        help="native width for --input-raw")
    parser.add_argument("--height", type=int, default=800,
                        help="native height for --input-raw")
    parser.add_argument("--output", type=Path, default=Path("screenshot.png"))
    parser.add_argument("--raw", type=Path, help="optional native RGB565 dump")
    parser.add_argument("--asset", type=Path, default=ASSET)
    parser.add_argument("--no-compare", action="store_true")
    parser.add_argument("--report", type=Path, help="JSON analysis path")
    parser.add_argument("--difference", type=Path, help="difference PNG path")
    parser.add_argument("--expected", type=Path, help="reference PNG path")
    parser.add_argument("--timeout", type=float, default=5.0,
                        help="seconds per reply")
    args = parser.parse_args()
    if args.timeout <= 0:
        parser.error("--timeout must be positive")
    if args.no_compare and any((args.report, args.difference, args.expected)):
        parser.error("analysis outputs require comparison")
    report_path = args.report or args.output.with_name(args.output.stem + ".analysis.json")
    diff_path = args.difference or args.output.with_name(args.output.stem + ".difference.png")
    expected_path = args.expected or args.output.with_name(args.output.stem + ".expected.png")
    outputs = [args.output] + ([args.raw] if args.raw else [])
    if not args.no_compare:
        outputs += [report_path, diff_path, expected_path]
    paths = [p.resolve() for p in outputs]
    if len(set(paths)) != len(paths):
        parser.error("output paths must be distinct")
    inputs = [p.resolve() for p in (args.input_raw, args.asset) if p]
    if set(paths) & set(inputs):
        parser.error("an output path would overwrite an input file")
    try:
        if args.input_raw:
            width, height = args.width, args.height
            pixels = args.input_raw.read_bytes()
            if (width, height) not in ((480, 800), (800, 480)) or len(pixels) != FRAME:
                raise ValueError("invalid raw framebuffer geometry or length")
        else:
            import serial
            # 115200 is CDC line coding; never use Arduino's 1200-bps DFU touch.
            with serial.Serial(args.port, 115200, timeout=min(0.1, args.timeout),
                               write_timeout=args.timeout, exclusive=True) as port:
                time.sleep(0.2)
                port.reset_input_buffer()
                width, height, pixels = capture(port, args.timeout)
        write_png(args.output, width, height, pixels)
        if args.raw:
            args.raw.write_bytes(pixels)
        print(f"{width}x{height} RGB565, {len(pixels)} bytes")
        print(f"SHA256: {hashlib.sha256(pixels).hexdigest()}")
        print(f"PNG: {args.output}")
        if args.no_compare:
            return 0
        asset = args.asset.read_bytes()
        reference = expected_logo(asset, width, height)
        report = analyze_pixels(pixels, reference, width, height)
        report["source"] = "offline" if args.input_raw else "USB/M4"
        report["asset_sha256"] = hashlib.sha256(asset).hexdigest()
        write_png(expected_path, width, height, reference)
        write_difference_png(diff_path, width, height, pixels, reference)
        report_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
        print(f"{report['status']}: {report['different_pixels']}/{width * height} "
              "different pixels")
        print_analysis(report)
        print(f"Reference: {expected_path}")
        print(f"Difference: {diff_path}")
        print(f"Analysis: {report_path}")
        return int(bool(report["different_pixels"]))
    except (OSError, ValueError, ImportError) as error:
        print(f"Capture failed: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
