#!/usr/bin/env python3
"""Exercise all M4 drawing commands over USB CDC."""
import argparse
import sys
import time

# Coordinates use the GIGA Display Shield's 800x480 landscape orientation.
COMMANDS = (
    "clear",
    "pixel white,400,220",
    "line red,800,200,0,200",
    "rect green,20,20,200,140",
    "fillrect blue,30,30,190,130",
    "square white,230,30,120",
    "fillsquare cyan,240,40,100",
    "circle yellow,470,110,80",
    "fillcircle magenta,680,110,70",
    "triangle red,100,240,20,430,200,430",
    "filltriangle green,350,240,250,430,450,430",
    "text white,500,300,3,Hello GIGA!",
)


def run_demo(port, delay=0.25):
    """Send commands sequentially; do not continue past a missing or bad ACK."""
    for number, command in enumerate(COMMANDS, 1):
        print(f"[{number:02d}/{len(COMMANDS):02d}] {command}", flush=True)
        started = time.monotonic()
        data = (command + "\n").encode("ascii")
        if port.write(data) != len(data):
            raise RuntimeError(f"Short serial write: {command}")
        port.flush()
        response = port.readline()
        elapsed = (time.monotonic() - started) * 1000
        if not response:
            raise RuntimeError(f"Timeout waiting for OK: {command}")
        if response.rstrip(b"\r\n") != b"OK":
            raise RuntimeError(f"{command}: {response.decode('ascii', errors='replace').strip()!r}")
        print(f"        OK ({elapsed:.1f} ms)", flush=True)
        if delay and number < len(COMMANDS):
            time.sleep(delay)
    print(f"PASS: {len(COMMANDS)}/{len(COMMANDS)} commands acknowledged.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", default="/dev/ttyACM0")
    parser.add_argument("--delay", type=float, default=0.25,
                        help="seconds between acknowledged commands (default: 0.25)")
    parser.add_argument("--dry-run", action="store_true",
                        help="print commands without connecting to the GIGA")
    args = parser.parse_args()
    if not 0 <= args.delay < float("inf"):
        parser.error("--delay must be a finite nonnegative number")
    if args.dry_run:
        print(*COMMANDS, sep="\n")
        return 0
    try:
        import serial
    except ImportError:
        print("pyserial is required (Debian: sudo apt install python3-serial).", file=sys.stderr)
        return 1
    try:
        with serial.Serial(args.port, 115200, timeout=17, write_timeout=7) as port:
            run_demo(port, args.delay)
    except (RuntimeError, OSError, serial.SerialException) as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        return 1
    except KeyboardInterrupt:
        print("\nInterrupted.", file=sys.stderr)
        return 130
    return 0


if __name__ == "__main__":
    sys.exit(main())
