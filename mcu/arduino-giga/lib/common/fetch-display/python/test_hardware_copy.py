#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Explicit real-board test: copy one region and verify the whole framebuffer."""
import argparse
import sys
import time
from pathlib import Path
from fetch_display import Client, Format, Frame, decode_image, compare


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", required=True)
    parser.add_argument("--source", nargs=4, type=int, default=(200, 300, 100, 100),
                        metavar=("X", "Y", "W", "H"))
    parser.add_argument("--destination", nargs=2, type=int, default=(300, 400),
                        metavar=("X", "Y"))
    parser.add_argument("--output-dir", type=Path, default=Path("hardware-copy"))
    parser.add_argument("--restore", action="store_true")
    args = parser.parse_args()
    try:
        import serial
        with serial.Serial(args.port, 115200, timeout=0.1, write_timeout=5,
                           exclusive=True) as port:
            time.sleep(0.2)
            port.reset_input_buffer()
            client = Client(port)
            frame = client.connect()
            if client.version != 2 or frame.format != Format.RGB565:
                raise ValueError("GFB2 RGB565 firmware required")
            source = tuple(args.source)
            destination = (*args.destination, *source[2:])
            size = frame.validate(source)
            frame.validate(destination)
            if size > 32768:
                raise ValueError("region exceeds GFB2 firmware staging capacity")
            args.output_dir.mkdir(parents=True, exist_ok=True)
            before = client.download()
            # Host frames/regions are tightly packed; the firmware is also packed.
            packed = Frame(frame.width, frame.height,
                           frame.width * frame.format.bpp, frame.format)
            region = client.download(source)
            if region != packed.extract(before, source):
                raise ValueError("source region differs from preceding full capture")
            original_destination = packed.extract(before, destination)
            expected = bytearray(before)
            packed.insert(expected, destination, region)
            decode_image(before, frame.width, frame.height, frame.format).save(
                args.output_dir / "before.png")
            decode_image(region, source[2], source[3], frame.format).save(
                args.output_dir / "source.png")
            client.upload(destination, region, frame)
            after = client.download()
            report, diff = compare(after, expected, frame.width, frame.height, frame.format)
            decode_image(after, frame.width, frame.height, frame.format).save(
                args.output_dir / "after.png")
            diff.save(args.output_dir / "difference.png")
            import json
            report.update(source=source, destination=destination,
                          changed_from_before=after != before)
            (args.output_dir / "result.json").write_text(json.dumps(report, indent=2) + "\n")
            print(f"{report['status']}: {report['different_pixels']}/{frame.width * frame.height} differing pixels")
            if before == expected:
                print("NOTE: source and destination pixels were already identical; no visible change expected.")
            if args.restore:
                client.upload(destination, original_destination, frame)
                if client.download() != before:
                    raise ValueError("restoration verification failed")
                print("Original framebuffer restored and verified.")
            return int(report["different_pixels"] != 0)
    except (OSError, ValueError, ImportError) as error:
        print(f"Hardware test failed: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
