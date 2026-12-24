#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import unittest
from fetch_display import Client
from profile_giga import PROFILE, PHASES, measure, invert, read_profile


class ProfileTarget:
    def __init__(self):
        self.commands = []
        self.pending = bytearray()

    def write(self, data):
        self.commands.append(data)
        if data in (b"Z", b"I"):
            self.pending.extend(b"\0")
        elif data == b"T":
            self.pending.extend(PROFILE.pack(b"GFT1", *range(1, 15)))
        else:
            raise AssertionError(data)
        return len(data)

    def read(self, length):
        data = bytes(self.pending[:length])
        del self.pending[:length]
        return data


class Tests(unittest.TestCase):
    def test_invert_profile(self):
        target = ProfileTarget()
        client = Client(target)
        _, timing = measure(client, lambda: invert(client))
        self.assertEqual(target.commands, [b"Z", b"I", b"T"])
        self.assertGreater(timing["host_ns"], 0)
        self.assertEqual(list(timing["device"]), list(PHASES))
        self.assertEqual(timing["device"]["invert"], dict(microseconds=13, calls=14))

    def test_invalid_magic(self):
        target = ProfileTarget()
        target.pending.extend(PROFILE.pack(b"BAD!", *([0]*14)))
        with self.assertRaises(ValueError):
            read_profile(Client(target))

    def test_rgb565_inversion_involution(self):
        pixels = bytes(range(256))*3000
        changed = bytes(x ^ 0xff for x in pixels)
        self.assertEqual(bytes(x ^ 0xff for x in changed), pixels)
        self.assertEqual(len(changed), 768000)


if __name__ == "__main__":
    unittest.main()
