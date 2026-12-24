#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Model the assembly region fragment arithmetic independently of its simulator."""
import random
import unittest
from fetch_display import Frame, Format, CHUNK


def relay(memory, width, rect, offset, count):
    x, y, w, h = rect
    start, row, pitch = (y * width + x) * 2, w * 2, width * 2
    output = bytearray()
    while count:
        line, within = divmod(offset, row)
        native = start + line * pitch + within
        block = native // CHUNK * CHUNK
        lane = native - block
        length = min(row - within, count, CHUNK - lane)
        assert 0 <= block <= len(memory) - CHUNK
        assert length > 0
        output.extend(memory[block + lane:block + lane + length])
        offset += length
        count -= length
    return bytes(output)


class RegionModel(unittest.TestCase):
    def test_fragment_arithmetic(self):
        randomizer = random.Random(747)
        for width, height in ((480, 800), (800, 480)):
            frame = Frame(width, height, width * 2, Format.RGB565)
            memory = bytes(range(256)) * (frame.size // 256)
            cases = [frame.whole, (width - 1, height - 1, 1, 1),
                     (200, 300, 100, 100), (1, 1, width - 2, 2)]
            for _ in range(100):
                x, y = randomizer.randrange(width), randomizer.randrange(height)
                cases.append((x, y, randomizer.randint(1, width - x),
                              randomizer.randint(1, height - y)))
            for rect in cases:
                expected = frame.extract(memory, rect)
                actual = b"".join(relay(memory, width, rect, i,
                                       min(CHUNK, len(expected) - i))
                                  for i in range(0, len(expected), CHUNK))
                self.assertEqual(actual, expected, rect)


if __name__ == "__main__":
    unittest.main()
