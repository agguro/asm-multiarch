#!/usr/bin/env python3
"""Check keyboard table and reference modifier handling (not ARM execution)."""
from pathlib import Path
import re
import unittest

ROWS = [
    tuple(int(x,16) for x in re.findall(r"0x[0-9a-f]{4}", line.split("@")[0]))
    for line in Path(__file__).with_name("azerty.S").read_text().splitlines()
    if ".hword" in line
]

def decode(usage, mod=0, caps=False):
    if not 0 <= usage < len(ROWS) or mod & 0x9d:
        return 0
    shift=bool(mod & 0x22)
    if mod & 0x40:
        level=2+shift
    else:
        level=shift ^ (caps and 97 <= ROWS[usage][0] <= 122)
    return ROWS[usage][level]

class Tests(unittest.TestCase):
    def test_letters(self):
        usages=(0x14,0x1a,0x08,0x15,0x17,0x1c,0x18,0x0c,0x12,0x13)
        self.assertEqual("".join(chr(decode(k)) for k in usages),"azertyuiop")
        self.assertEqual("".join(chr(decode(k)) for k in (0x04,0x16,0x07,0x09,0x0a,0x0b,0x0d,0x0e,0x0f,0x33)),"qsdfghjklm")
        self.assertEqual("".join(chr(decode(k)) for k in (0x1d,0x1b,0x06,0x19,0x05,0x11)),"wxcvbn")
    def test_numbers_and_modifiers(self):
        self.assertEqual("".join(chr(decode(k,2)) for k in range(0x1e,0x28)),"1234567890")
        self.assertEqual("".join(chr(decode(k)) for k in range(0x1e,0x28)),"&é\"'(§è!çà")
        self.assertEqual(decode(0x14,0,True),ord("A"))
        self.assertEqual(decode(0x14,0x20,True),ord("a"))
        self.assertEqual(decode(0x1f,0x40),ord("@"))
        self.assertEqual(decode(0x08,0x40),ord("€"))
        self.assertEqual(decode(0x10),ord(","))
        self.assertEqual(decode(0x36,2),ord("."))
        self.assertEqual(decode(0x14,1),0)
        self.assertEqual(decode(0x14,4),0)
    def test_table(self):
        self.assertEqual(len(ROWS),0x68)
        self.assertTrue(all(len(row)==4 for row in ROWS))
        self.assertEqual(decode(0x68),0)
        self.assertEqual(decode(0x28),10)
        self.assertEqual(decode(0x2a),8)
        self.assertEqual(decode(0x58),10)

if __name__=="__main__":
    unittest.main()
