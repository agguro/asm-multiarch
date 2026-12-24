#!/usr/bin/env python3
import argparse
import asyncio
from pathlib import Path
import struct
import unittest

from check_ram import allocated, validate
from relocate_draw import relocate
from send import ACK, MESSAGE, address_value, exchange, payload

ROOT = Path(__file__).resolve().parents[1]


class Client:
    def __init__(self, count=0, advance=True, echo=None):
        self.count = count
        self.advance = advance
        self.echo = echo

    async def read_gatt_char(self, uuid):
        if uuid == ACK:
            return struct.pack("<I", self.count)
        assert uuid == MESSAGE
        return self.message if self.echo is None else self.echo

    async def write_gatt_char(self, uuid, data, response):
        assert uuid == MESSAGE and response
        self.message = data
        if self.advance:
            self.count = (self.count + 1) & 0xffffffff


class Tests(unittest.TestCase):
    def test_payload(self):
        self.assertEqual(payload("Hello GIGA"), b"Hello GIGA")
        self.assertEqual(payload("x"*20), b"x"*20)
        for bad in ["", "x"*21, "é", "a\n"]:
            with self.assertRaises(ValueError):
                payload(bad)

    def test_address(self):
        self.assertEqual(address_value("aa:bb:cc:dd:ee:ff"), "AA:BB:CC:DD:EE:FF")
        with self.assertRaises(argparse.ArgumentTypeError):
            address_value("GIGA-AS")

    def test_exchange(self):
        for before in (0, 0xffffffff):
            count, elapsed = asyncio.run(exchange(Client(before), b"abc"))
            self.assertEqual(count, (before+1)&0xffffffff)
            self.assertGreaterEqual(elapsed, 0)

    def test_timeout_and_readback(self):
        with self.assertRaises(TimeoutError):
            asyncio.run(exchange(Client(advance=False), b"abc", timeout=0))
        with self.assertRaises(ValueError):
            asyncio.run(exchange(Client(echo=b"bad"), b"abc"))

    def test_sram_guard(self):
        m7 = allocated("  7 .lwip_sec 00047e93 30000000 30000000 00000000 2**0\n ALLOC\n")
        m4 = [(".text",0x08100000,0x08101200), (".bss",0x38000500,0x38000540)]
        validate(m7,m4,"",0x38004000)
        with self.assertRaises(ValueError):
            validate(m7+[(".bad",0x38000000,0x38000020)],m4,"",0x38004000)
        with self.assertRaises(ValueError):
            validate(m7,m4,"08050000 T OPENAMP_init",0x38004000)

    def test_relocation(self):
        patched = relocate(".equ DRAW_MAILBOX, 0x30044000\n",
                           (ROOT/"include/ble.inc").read_text())
        self.assertIn(".equ DRAW_MAILBOX, 0x38000000", patched)


if __name__ == "__main__":
    unittest.main(verbosity=2)
