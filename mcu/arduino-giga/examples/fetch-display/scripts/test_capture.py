#!/usr/bin/env python3
"""Host protocol and pixel mapping tests; no serial device required."""
import io
import unittest

from capture import (analyze_pixels, CHUNK, HEADER, WORD, capture, expected_logo, fnv1a,
                     pixel_differences, FRAME)


class FakePort:
    def __init__(self, data, width=480, height=800, corrupt=False):
        self.data = data
        self.width = width
        self.height = height
        self.corrupt = corrupt
        self.offset = 0
        self.pending = io.BytesIO()

    def write(self, command):
        if command == b"S":
            self.offset = 0
            self.pending = io.BytesIO(HEADER.pack(
                b"GFB1", self.width, self.height, len(self.data)))
        elif command == b"N":
            block = self.data[self.offset:self.offset + CHUNK]
            checksum = fnv1a(block) ^ int(self.corrupt)
            self.pending = io.BytesIO(block + WORD.pack(checksum))
            self.offset += CHUNK
        else:
            raise AssertionError(command)
        return len(command)

    def read(self, size):
        return self.pending.read(min(size, 137))


class CaptureTests(unittest.TestCase):
    def test_analysis_high_byte_lane(self):
        # A synthetic 8x2 framebuffer, high byte of every fourth pixel
        # replaced with the high byte of the next pixel (where possible).
        expected = bytes((i if j % 2 == 0 else i + 32)
                         for i in range(16) for j in range(2))
        actual = bytearray(expected)
        for i in (3, 11):
            actual[i * 2 + 1] = expected[(i + 1) * 2 + 1]
        report = analyze_pixels(actual, expected, 8, 2)
        self.assertEqual(report["different_pixels"], 2)
        self.assertEqual(report["high_byte_only"], 2)
        self.assertEqual(report["low_byte_only"], 0)
        self.assertEqual(report["x_mod4"], {3: 2})
        self.assertEqual(report["byte_offset_mod8"], {7: 2})
        self.assertEqual(report["byte_neighbor_matches"][0]["delta"], 2)
        self.assertEqual(report["byte_neighbor_matches"][0]["count"], 2)

    def test_analysis_identical(self):
        pixels = bytes(32)
        report = analyze_pixels(pixels, pixels, 8, 2)
        self.assertEqual(report["status"], "PASS")
        self.assertEqual(report["different_pixels"], 0)
        self.assertIsNone(report["bounding_box"])

    def test_analysis_byte_categories(self):
        report = analyze_pixels(b"\x01\x00\x00\x01\x01\x01",
                                bytes(6), 3, 1)
        self.assertEqual(report["low_byte_only"], 1)
        self.assertEqual(report["high_byte_only"], 1)
        self.assertEqual(report["both_bytes"], 1)
        self.assertEqual(report["different_bytes"], 4)

    def test_hash(self):
        self.assertEqual(fnv1a(b"hello"), 0x4F9F2CAB)

    def test_full_frame(self):
        pixels = bytes(range(256)) * (FRAME // 256)
        self.assertEqual(capture(FakePort(pixels)), (480, 800, pixels))

    def test_checksum_error(self):
        with self.assertRaisesRegex(ValueError, "checksum"):
            capture(FakePort(bytes(FRAME), corrupt=True))

    def test_invalid_length(self):
        with self.assertRaisesRegex(ValueError, "length"):
            capture(FakePort(bytes(1024)))

    def test_invalid_geometry(self):
        with self.assertRaisesRegex(ValueError, "header"):
            capture(FakePort(bytes(FRAME), 640, 600))

    def test_logo_mapping(self):
        asset = bytearray(400 * 400 * 2)
        asset[:2] = b"\x00\xf8"
        asset[-2:] = b"\x1f\x00"
        for width, height in ((480, 800), (800, 480)):
            frame = expected_logo(asset, width, height)
            left, top = (width - 400) // 2, (height - 400) // 2
            red_x, red_y = (399, 0) if width == 480 else (0, 0)
            blue_x, blue_y = (0, 399) if width == 480 else (399, 399)
            red = ((top + red_y) * width + left + red_x) * 2
            blue = ((top + blue_y) * width + left + blue_x) * 2
            self.assertEqual(frame[red:red + 2], b"\x00\xf8")
            self.assertEqual(frame[blue:blue + 2], b"\x1f\x00")
            self.assertEqual(pixel_differences(frame, bytes(FRAME)), 2)


if __name__ == "__main__":
    unittest.main()
