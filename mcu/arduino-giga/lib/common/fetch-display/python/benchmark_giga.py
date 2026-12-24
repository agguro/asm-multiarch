#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Compare actual GFB2 transfer phases, not image conversion or file I/O."""
import argparse
from contextlib import contextmanager
import hashlib
import json
from pathlib import Path
import re
import statistics
import subprocess
import sys
import tempfile
import time

from fetch_display import Client, Format

DEFAULT_NATIVE = Path(__file__).resolve().parents[1] / "x86_64/build/fetch-display"


@contextmanager
def connected(port, timeout=5.0):
    import serial
    with serial.Serial(port, 115200, timeout=min(0.1, timeout),
                       write_timeout=timeout, exclusive=True) as device:
        time.sleep(0.2)
        device.reset_input_buffer()
        client = Client(device, timeout)
        frame = client.connect()
        if client.version != 2 or frame.format != Format.RGB565:
            raise ValueError("GFB2 RGB565 firmware required")
        if (frame.width, frame.height) not in ((480, 800), (800, 480)):
            raise ValueError("native GIGA framebuffer geometry required")
        if frame.pitch != frame.width * 2:
            raise ValueError("packed framebuffer required")
        yield client, frame


def python_trial(client, frame, data):
    start = time.perf_counter_ns()
    client.upload_tiled(frame.whole, data, frame)
    end_upload = time.perf_counter_ns()
    actual = client.download(frame.whole)
    end_download = time.perf_counter_ns()
    if client.frame != frame or actual != data:
        raise ValueError("Python upload/readback mismatch")
    return end_upload - start, end_download - end_upload


def parse_timings(output, pixels):
    if not re.search(rf"^PASS: 0/{pixels} different pixels$", output, re.M):
        raise ValueError("native upload did not report exact pixel equality: " + output.strip())
    result = []
    for key in ("upload_ns", "download_ns"):
        fields = re.findall(rf"^{key}=([0-9]+)$", output, re.M)
        if len(fields) != 1 or int(fields[0]) <= 0:
            raise ValueError(f"invalid native timing: {key}")
        result.append(int(fields[0]))
    return tuple(result)


def native_trial(binary, port, path, frame, data):
    path.write_bytes(data)
    result = subprocess.run([str(binary), "bench-put", port, str(path),
                             "0", "0", str(frame.width), str(frame.height)],
                            capture_output=True, text=True, timeout=300)
    if result.returncode:
        raise ValueError("native trial failed: " + result.stdout + result.stderr)
    return parse_timings(result.stdout, frame.width * frame.height)


def summary(samples, payload_bytes):
    result = {}
    for implementation in ("Python", "GNU-as"):
        rows = [r for r in samples if r["implementation"] == implementation]
        result[implementation] = {}
        for direction in ("upload", "download"):
            ns = statistics.median(r[direction + "_ns"] for r in rows)
            result[implementation][direction] = {
                "median_ns": ns, "median_seconds": ns / 1e9,
                "median_mib_per_second": payload_bytes / (1024**2) / (ns / 1e9)}
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", required=True)
    parser.add_argument("--native", type=Path, default=DEFAULT_NATIVE)
    parser.add_argument("--rounds", type=int, default=4,
                        help="paired rounds, alternating implementation order")
    parser.add_argument("--output", type=Path, default=Path("benchmark-giga.json"))
    args = parser.parse_args()
    if args.rounds < 1:
        parser.error("--rounds must be positive")
    binary = args.native.resolve()
    if not binary.is_file():
        parser.error("build the native client with make first")
    if args.output.exists():
        parser.error("output already exists; choose a fresh report filename")
    original = None
    samples = []
    failed = False
    restored = False
    recovery_written = False
    frame = None
    try:
        # Keep a durable recovery copy before any writes to the framebuffer.
        with connected(args.port) as (client, frame):
            original = client.download()
        backup = args.output.with_suffix(".original.rgb565")
        if backup.exists():
            raise ValueError(f"backup already exists: {backup}")
        with backup.open("xb") as file:
            file.write(original)
        recovery_written = True
        alternate = bytes(value ^ 0xff for value in original)
        print(f"Frame: {frame.width}x{frame.height}, {len(original)} packed bytes", flush=True)
        print(f"Recovery image: {backup}", flush=True)
        print("The screen will temporarily alternate between original and inverted pixels.", flush=True)
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "payload.rgb565"
            for run in range(args.rounds):
                order = ("Python", "GNU-as") if run % 2 == 0 else ("GNU-as", "Python")
                # Exactly the same changed payload for both implementations.
                # Untimed restoration before each trial ensures that writes change pixels.
                data = alternate
                for implementation in order:
                    with connected(args.port) as (client, current):
                        if current != frame:
                            raise ValueError("framebuffer layout changed")
                        client.upload_tiled(frame.whole, original, frame)
                        if client.download() != original:
                            raise ValueError("untimed restoration mismatch")
                        if implementation == "Python":
                            upload, download = python_trial(client, frame, data)
                    if implementation == "GNU-as":
                        upload, download = native_trial(binary, args.port, path, frame, data)
                    samples.append(dict(round=run + 1, implementation=implementation,
                                        upload_ns=upload, download_ns=download,
                                        pixels_verified=frame.width * frame.height))
                    print(f"{run+1:2d} {implementation:7s} upload {upload/1e9:8.3f}s "
                          f"download {download/1e9:8.3f}s  PASS", flush=True)
    except KeyboardInterrupt:
        print("Benchmark interrupted; restoring original frame.", file=sys.stderr)
        failed = True
    except (OSError, ValueError, ImportError, subprocess.SubprocessError) as error:
        print(f"Benchmark failed: {error}", file=sys.stderr)
        failed = True
    finally:
        if original is not None and frame is not None and recovery_written:
            try:
                # A failed transfer can leave the firmware waiting for a packet.
                if failed:
                    time.sleep(6)
                with connected(args.port) as (client, current):
                    if current != frame:
                        raise ValueError("framebuffer layout changed; not restoring")
                    client.upload_tiled(frame.whole, original, frame)
                    if client.download() != original:
                        raise ValueError("recovery readback mismatch")
                restored = True
                print("Original framebuffer restored and verified.", flush=True)
            except (OSError, ValueError, ImportError) as error:
                print(f"Restoration failed: {error}; recovery file: {backup}", file=sys.stderr)
                failed = True
    report = dict(status="FAIL" if failed else "PASS", restored=restored,
                  frame=None if frame is None else dict(width=frame.width, height=frame.height,
                                                       bytes=frame.size, format=frame.format.name),
                  payload_sha256=None if original is None else hashlib.sha256(
                      bytes(v ^ 0xff for v in original)).hexdigest(),
                  samples=samples)
    if not failed:
        report["summary"] = summary(samples, len(original))
        print("\nMedian transfer time and useful data throughput:")
        for direction in ("upload", "download"):
            py, asm = (report["summary"][name][direction] for name in ("Python", "GNU-as"))
            print(f"{direction:8s} Python {py['median_seconds']:.3f}s "
                  f"({py['median_mib_per_second']:.3f} MiB/s)  "
                  f"GNU-as {asm['median_seconds']:.3f}s "
                  f"({asm['median_mib_per_second']:.3f} MiB/s)  "
                  f"speedup {py['median_ns']/asm['median_ns']:.2f}x")
    with args.output.open("x", encoding="utf-8") as file:
        json.dump(report, file, indent=2)
        file.write("\n")
    print(f"Report: {args.output}")
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
