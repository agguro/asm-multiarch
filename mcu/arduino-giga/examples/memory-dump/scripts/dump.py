#!/usr/bin/env python3
"""Read documented ROM/Flash ranges through the GIGA USB CDC example."""
import argparse
import hashlib
import pathlib
import struct
import time
import zlib

REGIONS = ((0x1FF00000, 0x1FF1E800), (0x08000000, 0x08200000))


def valid_range(address, length):
    return (address >= 0 and length > 0 and
            address % 4 == 0 and length % 4 == 0 and
            any(lo <= address < hi and length <= hi - address
                for lo, hi in REGIONS))


def read_exact(port, count):
    data = bytearray()
    while len(data) < count:
        chunk = port.read(count - len(data))
        if not chunk:
            raise TimeoutError(f"received {len(data)}/{count} bytes")
        data.extend(chunk)
    return bytes(data)


def receive(port, address, length):
    if not valid_range(address, length):
        raise ValueError("range must be word-aligned and inside documented ROM or Flash")
    port.write(b"PING\n")
    if port.readline().strip() != b"GIGA-MEMDUMP/1":
        raise RuntimeError("unexpected device or firmware")
    port.write(f"DUMP {address:08x} {length:08x}\n".encode("ascii"))
    header = port.readline().strip()
    if header != b"OK":
        raise RuntimeError(f"device rejected request: {header!r}")
    data = read_exact(port, length)
    expected, = struct.unpack("<I", read_exact(port, 4))
    if zlib.crc32(data) != expected:
        raise ValueError("CRC32 mismatch")
    return data


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--device", required=True)
    parser.add_argument("--address", type=lambda s: int(s, 0), required=True)
    parser.add_argument("--length", type=lambda s: int(s, 0), required=True)
    parser.add_argument("--output", type=pathlib.Path, required=True)
    args = parser.parse_args()
    if not valid_range(args.address, args.length):
        parser.error("range must be word-aligned and inside documented ROM or Flash")
    if args.output.exists():
        parser.error("output already exists")
    try:
        import serial
    except ImportError:
        parser.exit(1, "Install python3-serial or pyserial first.\n")
    try:
        with serial.Serial(args.device, 115200, timeout=5, write_timeout=5,
                           exclusive=True) as port:
            time.sleep(1)
            port.reset_input_buffer()
            data = receive(port, args.address, args.length)
        # Exclusive create: never overwrite an existing dump.
        with args.output.open("xb") as f:
            f.write(data)
        print(f"{len(data)} bytes; SHA256 {hashlib.sha256(data).hexdigest()}")
    except (OSError, ValueError, RuntimeError) as exc:
        parser.exit(1, f"Dump failed: {exc}\n")


if __name__ == "__main__":
    main()
