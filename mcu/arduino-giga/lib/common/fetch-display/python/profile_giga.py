#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Profile GFB2 on-device processing and a local RGB565 inversion."""
import argparse
import hashlib
import json
from pathlib import Path
import struct
import sys
import time

from benchmark_giga import connected

PROFILE = struct.Struct("<4s14I")
PHASES = ("usb_rx", "usb_tx", "mailbox", "pack", "hash", "commit", "invert")


def reset_profile(client):
    client.send(b"Z")
    client.status()


def read_profile(client):
    magic, *values = PROFILE.unpack(client.read(PROFILE.size))
    if magic != b"GFT1":
        raise ValueError("invalid GFT1 profile response")
    return {name: {"microseconds": values[i*2], "calls": values[i*2+1]}
            for i, name in enumerate(PHASES)}


def measure(client, operation):
    reset_profile(client)
    start = time.perf_counter_ns()
    result = operation()
    elapsed = time.perf_counter_ns() - start
    client.send(b"T")
    stats = read_profile(client)
    return result, dict(host_ns=elapsed, device=stats)


def invert(client):
    client.send(b"I")
    client.status()


def show(name, report):
    print(f"\n{name}: host {report['host_ns']/1e6:.3f} ms")
    for phase, values in report["device"].items():
        if values["calls"]:
            print(f"  {phase:12s} {values['microseconds']/1000:10.3f} ms  "
                  f"({values['calls']} calls)")
    print("  Note: mailbox is included in pack; hash can overlap both.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", required=True)
    parser.add_argument("--output", type=Path, default=Path("profile-giga.json"))
    parser.add_argument("--invert-only", action="store_true",
                        help="invert locally without framebuffer transfers; leave image inverted")
    args = parser.parse_args()
    if args.output.exists():
        parser.error("output already exists")
    backup = args.output.with_suffix(".original.rgb565")
    if not args.invert_only and backup.exists():
        parser.error("recovery file already exists")
    report = {"status": "FAIL", "restored": False, "phases": {},
              "invert_only": args.invert_only}
    original = frame = None
    recovery_written = False
    failed = False
    try:
        with connected(args.port) as (client, frame):
            report["frame"] = dict(width=frame.width, height=frame.height,
                                   bytes=frame.size)
            if args.invert_only:
                _, timing = measure(client, lambda: invert(client))
                report["phases"]["invert"] = timing
                show("Local inversion (no framebuffer transfer)", timing)
                report["status"] = "COMPLETE"
                print("Screen left inverted; repeat the command to invert it again.")
            else:
                original = client.download()
                with backup.open("xb") as file:
                    file.write(original)
                recovery_written = True
                report["original_sha256"] = hashlib.sha256(original).hexdigest()
                changed = bytes(value ^ 0xff for value in original)
                _, timing = measure(client, lambda: client.upload_tiled(frame.whole, changed, frame))
                report["phases"]["upload"] = timing
                show("Upload", timing)
                data, timing = measure(client, lambda: client.download())
                report["phases"]["download"] = timing
                show("Download", timing)
                if data != changed:
                    raise ValueError("upload verification failed")
                print(f"PASS: 0/{frame.width*frame.height} different pixels")
                _, timing = measure(client, lambda: invert(client))
                report["phases"]["invert"] = timing
                show("Local inversion (no framebuffer transfer)", timing)
                if client.download() != original:
                    raise ValueError("local inversion readback mismatch")
                report["restored"] = True
                report["status"] = "PASS"
                print("Original framebuffer restored and verified.")
    except (OSError, ValueError, ImportError, KeyboardInterrupt) as error:
        print(f"Profile failed: {error}", file=sys.stderr)
        failed = True
    finally:
        if recovery_written and not report["restored"]:
            try:
                time.sleep(6)
                with connected(args.port) as (client, current):
                    if current != frame:
                        raise ValueError("framebuffer layout changed")
                    client.upload_tiled(frame.whole, original, frame)
                    if client.download() != original:
                        raise ValueError("recovery verification failed")
                report["restored"] = True
                print("Original framebuffer restored after error.")
            except (OSError, ValueError, ImportError) as error:
                print(f"Recovery failed: {error}; recovery image: {backup}", file=sys.stderr)
                failed = True
    with args.output.open("x", encoding="utf-8") as file:
        json.dump(report, file, indent=2)
        file.write("\n")
    print(f"Report: {args.output}")
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
