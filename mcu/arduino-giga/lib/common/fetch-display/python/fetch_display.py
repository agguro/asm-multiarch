#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Generic GIGA framebuffer client and GFB2 reference simulator."""
import argparse
from dataclasses import dataclass
from enum import IntEnum
import hashlib
import json
from pathlib import Path
import struct
import sys
import time

CHUNK = 1024
# GFB2 firmware currently stages at most this many packed bytes per W.
UPLOAD_LIMIT = 32768
MAX_BYTES = 8 * 1024 * 1024
HEADER = struct.Struct("<4sIII")
EXTRA = struct.Struct("<II")
REGION = struct.Struct("<IIII")
WORD = struct.Struct("<I")


class Format(IntEnum):
    RGB565 = 1
    BGR888 = 2
    ARGB8888 = 3

    @property
    def bpp(self):
        return {1: 2, 2: 3, 3: 4}[self.value]


@dataclass(frozen=True)
class Frame:
    width: int
    height: int
    pitch: int
    format: Format

    def __post_init__(self):
        if not (0 < self.width <= 8192 and 0 < self.height <= 8192
                and self.width * self.format.bpp <= self.pitch
                and self.pitch * self.height <= MAX_BYTES):
            raise ValueError("invalid framebuffer layout")

    @property
    def size(self):
        return self.pitch * self.height

    @property
    def whole(self):
        return (0, 0, self.width, self.height)

    def validate(self, rect):
        x, y, w, h = rect
        if not (x >= 0 and y >= 0 and w > 0 and h > 0
                and x + w <= self.width and y + h <= self.height):
            raise ValueError("region outside registered framebuffer")
        return w * h * self.format.bpp

    def rows(self, rect):
        self.validate(rect)
        x, y, w, h = rect
        bpp = self.format.bpp
        for line in range(y, y + h):
            start = line * self.pitch + x * bpp
            yield slice(start, start + w * bpp)

    def extract(self, memory, rect):
        if len(memory) != self.size:
            raise ValueError("incorrect framebuffer size")
        return b"".join(memory[row] for row in self.rows(rect))

    def insert(self, memory, rect, data):
        if len(memory) != self.size or len(data) != self.validate(rect):
            raise ValueError("incorrect payload size")
        offset = 0
        for row in self.rows(rect):
            length = row.stop - row.start
            memory[row] = data[offset:offset + length]
            offset += length


def fnv1a(data):
    value = 0x811C9DC5
    for byte in data:
        value = ((value ^ byte) * 0x01000193) & 0xFFFFFFFF
    return value


def packet(data):
    return data + WORD.pack(fnv1a(data))


def unpack_packet(data):
    body, checksum = data[:-4], WORD.unpack(data[-4:])[0]
    if fnv1a(body) != checksum:
        raise ValueError("block checksum mismatch")
    return body


class Client:
    def __init__(self, port, timeout=5.0):
        self.port = port
        self.timeout = timeout
        self.frame = None
        self.version = None

    def send(self, data):
        if self.port.write(data) != len(data):
            raise OSError("incomplete command write")

    def read(self, length):
        end = time.monotonic() + self.timeout
        data = bytearray()
        while len(data) < length:
            if time.monotonic() >= end:
                raise TimeoutError(f"received {len(data)}/{length} bytes")
            data.extend(self.port.read(length - len(data)))
        return bytes(data)

    def connect(self):
        self.send(b"S")
        magic, w, h, size = HEADER.unpack(self.read(HEADER.size))
        if magic == b"GFB1":
            if (w, h) not in ((480, 800), (800, 480)):
                raise ValueError("invalid GFB1 geometry")
            fmt, pitch = Format.RGB565, w * 2
            self.version = 1
        elif magic == b"GFB2":
            fmt, pitch = EXTRA.unpack(self.read(EXTRA.size))
            fmt = Format(fmt)
            self.version = 2
        else:
            raise ValueError("unknown framebuffer protocol")
        self.frame = Frame(w, h, pitch, fmt)
        if size != self.frame.size:
            raise ValueError("invalid framebuffer size")
        return self.frame

    def status(self):
        code = self.read(1)[0]
        if code:
            raise ValueError(f"target rejected request (status {code}: " +
                             {1: "invalid request", 2: "checksum error",
                              3: "staging capacity exceeded"}.get(code, "unknown") + ")")

    def download(self, rect=None):
        frame = self.connect()
        rect = frame.whole if rect is None else rect
        size = frame.validate(rect)
        if self.version == 1:
            # The existing firmware cannot select regions on the board.
            size = frame.size
        else:
            self.send(b"R" + REGION.pack(*rect))
            self.status()
        data = bytearray()
        for offset in range(0, size, CHUNK):
            length = min(CHUNK, size - offset)
            self.send(b"N")
            data.extend(unpack_packet(self.read(length + WORD.size)))
        if self.version == 1:
            return frame.extract(data, rect)
        return bytes(data)

    def upload(self, rect, data, frame=None):
        current = self.connect()
        if self.version != 2:
            raise ValueError("GFB1 is read-only; GFB2 firmware is required")
        if frame is not None and current != frame:
            raise ValueError("framebuffer layout changed")
        if len(data) != current.validate(rect):
            raise ValueError("incorrect upload length")
        self.send(b"W" + REGION.pack(*rect))
        self.status()
        for offset in range(0, len(data), CHUNK):
            self.send(packet(data[offset:offset + CHUNK]))
            self.status()


    def upload_tiled(self, rect, data, frame, progress=None):
        """Upload packed rows in individually checked, bounded transactions."""
        if len(data) != frame.validate(rect):
            raise ValueError("incorrect upload length")
        x, y, width, height = rect
        row_bytes = width * frame.format.bpp
        rows = UPLOAD_LIMIT // row_bytes
        if not rows:
            raise ValueError("packed row exceeds target staging capacity")
        for first in range(0, height, rows):
            count = min(rows, height - first)
            strip = memoryview(data)[first * row_bytes:(first + count) * row_bytes]
            self.upload((x, y + first, width, count), bytes(strip), frame)
            if progress is not None:
                progress(y + first, y + first + count - 1)


def prepare_fullscreen(image, frame, background=(0, 0, 0), rotate="auto"):
    """Fit without distortion, rotate clockwise into native framebuffer order."""
    from PIL import Image, ImageOps
    image = ImageOps.exif_transpose(image).convert("RGBA")
    if rotate == "auto":
        # The GIGA's landscape panel is mounted over a native portrait buffer.
        angle = 90 if (frame.width, frame.height) == (480, 800) and image.width > image.height else 0
    else:
        angle = int(rotate)
    if angle not in (0, 90, 180, 270):
        raise ValueError("rotation must be 0, 90, 180 or 270 degrees")
    # Fit in visual coordinates before rotating into native coordinates.
    size = ((frame.height, frame.width) if angle in (90, 270)
            else (frame.width, frame.height))
    image = ImageOps.pad(image, size, method=Image.Resampling.LANCZOS,
                         color=(*background, 255), centering=(0.5, 0.5))
    if angle:
        image = image.transpose({90: Image.Transpose.ROTATE_270,
                                 180: Image.Transpose.ROTATE_180,
                                 270: Image.Transpose.ROTATE_90}[angle])
    return image


class Simulator:
    """Serial-like reference target; no hardware or arbitrary RAM access."""
    def __init__(self, frame, memory=None):
        self.frame = frame
        self.memory = bytearray(frame.size) if memory is None else bytearray(memory)
        if len(self.memory) != frame.size:
            raise ValueError("invalid simulated framebuffer")
        self.output = bytearray()
        self.pending = bytearray()
        self.mode = None
        self.rect = None
        self.transfer = b""
        self.offset = 0

    def read(self, length):
        data = bytes(self.output[:length])
        del self.output[:length]
        return data

    def write(self, data):
        self.pending.extend(data)
        while self.pending:
            if self.mode == "write":
                remaining = self.frame.validate(self.rect) - len(self.transfer)
                length = min(CHUNK, remaining)
                if len(self.pending) < length + 4:
                    break
                block = bytes(self.pending[:length + 4])
                del self.pending[:length + 4]
                try:
                    self.transfer.extend(unpack_packet(block))
                except ValueError:
                    self.output.append(2)
                    self.mode = None
                    self.pending.clear()
                    break
                if len(self.transfer) == self.frame.validate(self.rect):
                    self.frame.insert(self.memory, self.rect, self.transfer)
                    self.mode = None
                self.output.append(0)
                continue
            command = self.pending[0]
            if command in (ord("R"), ord("W")):
                if len(self.pending) < 1 + REGION.size:
                    break
                rect = REGION.unpack_from(self.pending, 1)
                del self.pending[:1 + REGION.size]
                try:
                    self.frame.validate(rect)
                except ValueError:
                    self.mode = None
                    self.output.append(1)
                    continue
                self.rect = rect
                self.offset = 0
                self.mode = "read" if command == ord("R") else "write"
                self.transfer = (self.frame.extract(self.memory, rect)
                                 if self.mode == "read" else bytearray())
                self.output.append(0)
                continue
            del self.pending[0]
            if command == ord("S"):
                self.mode = None
                self.output.extend(HEADER.pack(b"GFB2", self.frame.width,
                                               self.frame.height, self.frame.size))
                self.output.extend(EXTRA.pack(self.frame.format, self.frame.pitch))
            elif command == ord("N") and self.mode == "read":
                block = self.transfer[self.offset:self.offset + CHUNK]
                self.output.extend(packet(block))
                self.offset += len(block)
                if self.offset == len(self.transfer):
                    self.mode = None
            else:
                self.output.append(1)
        return len(data)


def encode_image(image, fmt, background=(0, 0, 0)):
    from PIL import Image
    rgba = image.convert("RGBA")
    if fmt == Format.ARGB8888:
        return rgba.tobytes("raw", "BGRA")
    matte = Image.new("RGBA", rgba.size, (*background, 255))
    rgb = Image.alpha_composite(matte, rgba).convert("RGB")
    if fmt == Format.BGR888:
        return rgb.tobytes("raw", "BGR")
    return b"".join(struct.pack("<H", (r >> 3) << 11 | (g >> 2) << 5 | (b >> 3))
                    for r, g, b in zip(*[iter(rgb.tobytes())] * 3))


def decode_image(data, width, height, fmt):
    from PIL import Image
    if len(data) != width * height * fmt.bpp:
        raise ValueError("incorrect packed image length")
    if fmt == Format.ARGB8888:
        return Image.frombytes("RGBA", (width, height), data, "raw", "BGRA")
    if fmt == Format.BGR888:
        return Image.frombytes("RGB", (width, height), data, "raw", "BGR")
    rgb = bytearray()
    for (value,) in struct.iter_unpack("<H", data):
        r, g, b = value >> 11, (value >> 5) & 63, value & 31
        rgb.extend(((r << 3) | (r >> 2), (g << 2) | (g >> 4), (b << 3) | (b >> 2)))
    return Image.frombytes("RGB", (width, height), bytes(rgb))


def compare(actual, expected, width, height, fmt):
    from PIL import Image
    if len(actual) != len(expected) or len(actual) != width * height * fmt.bpp:
        raise ValueError("reference size mismatch")
    bpp = fmt.bpp
    mask = bytearray(width * height)
    count = 0
    bounds = None
    samples = []
    for i in range(width * height):
        start = i * bpp
        a, e = actual[start:start + bpp], expected[start:start + bpp]
        if a != e:
            x, y = i % width, i // width
            count += 1
            mask[i] = 255
            bounds = ([x, y, x, y] if bounds is None else
                      [min(bounds[0], x), min(bounds[1], y),
                       max(bounds[2], x), max(bounds[3], y)])
            if len(samples) < 20:
                samples.append(dict(x=x, y=y, actual=a.hex(), expected=e.hex()))
    report = dict(status="FAIL" if count else "PASS", width=width, height=height,
                  pixel_format=fmt.name, total_pixels=width * height,
                  different_pixels=count, different_percent=100 * count / (width * height),
                  bounding_box=bounds, first_differences=samples,
                  actual_sha256=hashlib.sha256(actual).hexdigest(),
                  expected_sha256=hashlib.sha256(expected).hexdigest())
    return report, Image.frombytes("L", (width, height), bytes(mask))


def main():
    from PIL import Image, ImageColor
    p = argparse.ArgumentParser(description=__doc__)
    source = p.add_mutually_exclusive_group(required=True)
    source.add_argument("--port")
    source.add_argument("--simulate", type=Path, help="PNG/image as simulated framebuffer")
    p.add_argument("--format", choices=[f.name for f in Format], default="RGB565",
                   help="simulator format only")
    p.add_argument("--pitch", type=int, help="simulator row stride in bytes")
    p.add_argument("--region", type=int, nargs=4, metavar=("X", "Y", "W", "H"))
    p.add_argument("--upload", type=Path, help="upload an image (GFB2 only)")
    p.add_argument("--fullscreen", action="store_true",
                   help="fit upload to full native framebuffer and tile the transfer")
    p.add_argument("--rotate", choices=("auto", "0", "90", "180", "270"),
                   help="fullscreen rotation clockwise (default: auto)")
    p.add_argument("--x", type=int, default=0)
    p.add_argument("--y", type=int, default=0)
    p.add_argument("--background", default="#000000", help="matte for formats without alpha")
    p.add_argument("--output", type=Path, default=Path("screenshot.png"))
    p.add_argument("--raw", type=Path)
    p.add_argument("--expected", type=Path, help="reference image, same size as output region")
    p.add_argument("--report", type=Path)
    p.add_argument("--difference", type=Path)
    p.add_argument("--save-frame", type=Path, help="save full simulated framebuffer")
    p.add_argument("--timeout", type=float, default=5.0)
    args = p.parse_args()
    if args.timeout <= 0 or (args.upload and args.region):
        p.error("positive timeout required; use --x/--y with --upload, not --region")
    if args.fullscreen and (not args.upload or args.x or args.y):
        p.error("--fullscreen requires --upload and position (0, 0)")
    if args.rotate is not None and not args.fullscreen:
        p.error("--rotate requires --fullscreen")
    if args.save_frame and not args.simulate:
        p.error("--save-frame is simulator only")
    if (args.report or args.difference) and not (args.expected or args.upload):
        p.error("comparison outputs require --expected or --upload")
    compare_enabled = bool(args.expected or args.upload)
    report_path = args.report or args.output.with_suffix(".analysis.json")
    diff_path = args.difference or args.output.with_suffix(".difference.png")
    outputs = [args.output, args.raw, args.save_frame]
    if compare_enabled:
        outputs.extend([report_path, diff_path])
    paths = [path.resolve() for path in outputs if path]
    inputs = [path.resolve() for path in (args.simulate, args.upload, args.expected) if path]
    if len(paths) != len(set(paths)) or set(paths) & set(inputs):
        p.error("output paths must be distinct and must not overwrite inputs")
    port = None
    try:
        bg = ImageColor.getrgb(args.background)
        if len(bg) != 3:
            raise ValueError("background must be an opaque RGB colour")
        if args.simulate:
            with Image.open(args.simulate) as image:
                fmt = Format[args.format]
                w, h = image.size
                frame = Frame(w, h, args.pitch if args.pitch is not None else w * fmt.bpp, fmt)
                port = Simulator(frame)
                frame.insert(port.memory, frame.whole, encode_image(image, fmt, bg))
        else:
            import serial
            port = serial.Serial(args.port, 115200, timeout=min(0.1, args.timeout),
                                 write_timeout=args.timeout, exclusive=True)
            time.sleep(0.2)
            port.reset_input_buffer()
        client = Client(port, args.timeout)
        frame = client.connect()
        version = client.version
        rect = tuple(args.region) if args.region else frame.whole
        reference = None
        if args.upload:
            if version != 2:
                raise ValueError("installed GFB1 firmware cannot upload; use --simulate")
            with Image.open(args.upload) as image:
                if args.fullscreen:
                    image = prepare_fullscreen(image, frame, bg, args.rotate or "auto")
                rect = (args.x, args.y, *image.size)
                frame.validate(rect)
                reference = encode_image(image, frame.format, bg)
        upload_data = reference
        if args.expected:
            with Image.open(args.expected) as image:
                if image.size != rect[2:]:
                    raise ValueError("reference dimensions do not match region")
                reference = encode_image(image, frame.format, bg)
        if args.upload:
            if len(upload_data) > UPLOAD_LIMIT:
                client.upload_tiled(rect, upload_data, frame,
                                    lambda first, last: print(
                                        f"Uploaded rows {first} - {last}", flush=True))
            else:
                client.upload(rect, upload_data, frame)
        data = client.download(rect)
        if frame != client.frame or version != client.version:
            raise ValueError("framebuffer layout changed during request")
        _, _, w, h = rect
        decode_image(data, w, h, frame.format).save(args.output)
        if args.raw:
            args.raw.write_bytes(data)
        if args.save_frame:
            decode_image(frame.extract(port.memory, frame.whole), frame.width,
                         frame.height, frame.format).save(args.save_frame)
        print(f"GFB{version} {w}x{h} {frame.format.name}, {len(data)} bytes")
        print(f"SHA256: {hashlib.sha256(data).hexdigest()}")
        if version == 1 and rect != frame.whole:
            print("GFB1: full frame downloaded; region cropped locally.")
        if reference is not None:
            report, mask = compare(data, reference, w, h, frame.format)
            report.update(region=rect, protocol=version,
                          transport="simulated" if args.simulate else "USB",
                          fullscreen=args.fullscreen)
            report_path.write_text(json.dumps(report, indent=2) + "\n")
            mask.save(diff_path)
            print(f"{report['status']}: {report['different_pixels']}/{w*h} different pixels")
            return int(report["different_pixels"] != 0)
        return 0
    except (OSError, ValueError, ImportError) as error:
        print(f"Capture failed: {error}", file=sys.stderr)
        return 2
    finally:
        if port is not None and hasattr(port, "close"):
            port.close()


if __name__ == "__main__":
    sys.exit(main())

