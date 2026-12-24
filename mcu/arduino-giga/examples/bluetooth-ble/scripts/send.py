#!/usr/bin/env python3
"""Write a short message to our GIGA and wait for its M4 display ACK."""
import argparse
import asyncio
import re
import struct
import time

MESSAGE = "c67b0002-4bf8-4a56-8b12-7b6f93b87747"
ACK = "c67b0003-4bf8-4a56-8b12-7b6f93b87747"


def address_value(value):
    if not re.fullmatch(r"(?:[0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}", value):
        raise argparse.ArgumentTypeError("Use the BLE address shown on your GIGA.")
    return value.upper()


def payload(value):
    try:
        data = value.encode("ascii")
    except UnicodeEncodeError as exc:
        raise ValueError("Use printable ASCII.") from exc
    if not 1 <= len(data) <= 20 or any(b < 32 or b > 126 for b in data):
        raise ValueError("Message must contain 1..20 printable ASCII characters.")
    return data


async def read_count(client):
    data = await client.read_gatt_char(ACK)
    if len(data) != 4:
        raise ValueError("Invalid GIGA acknowledgement size.")
    return struct.unpack("<I", data)[0]


async def exchange(client, data, timeout=5.0):
    before = await read_count(client)
    expected = (before + 1) & 0xFFFFFFFF
    start = time.monotonic()
    await client.write_gatt_char(MESSAGE, data, response=True)
    while True:
        count = await read_count(client)
        if count == expected:
            echo = bytes(await client.read_gatt_char(MESSAGE))
            if echo != data:
                raise ValueError("GATT message read-back differs.")
            return count, time.monotonic() - start
        if count != before:
            raise ValueError("Unexpected ACK counter; concurrent writes?")
        if time.monotonic() - start >= timeout:
            raise TimeoutError("M4 display acknowledgement timed out.")
        await asyncio.sleep(0.1)


async def run(address, data):
    from bleak import BleakClient

    async with BleakClient(address, timeout=15.0) as client:
        count, elapsed = await exchange(client, data)
        print(f"PASS: M4 display ACK {count}, {len(data)} bytes, {elapsed*1000:.1f} ms")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--address", required=True, type=address_value)
    parser.add_argument("--message", default="Hello GIGA")
    args = parser.parse_args()
    try:
        data = payload(args.message)
        asyncio.run(run(args.address, data))
    except Exception as exc:
        parser.exit(1, f"FAIL: {exc}\n")


if __name__ == "__main__":
    main()
