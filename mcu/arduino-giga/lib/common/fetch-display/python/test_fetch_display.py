#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import unittest
from PIL import Image
from fetch_display import (Client, Frame, Format, Simulator, HEADER, REGION,
                           CHUNK, packet, encode_image, decode_image, compare,
                           prepare_fullscreen, UPLOAD_LIMIT)


class Legacy:
    def __init__(self):
        self.memory = bytes(range(256)) * 3000
        self.offset = 0
        self.pending = bytearray()
        self.commands = []

    def write(self, data):
        self.commands.append(data)
        if data == b"S":
            self.offset = 0
            self.pending.extend(HEADER.pack(b"GFB1", 480, 800, len(self.memory)))
        elif data == b"N":
            self.pending.extend(packet(self.memory[self.offset:self.offset + CHUNK]))
            self.offset += CHUNK
        else:
            raise AssertionError("unexpected legacy command")
        return len(data)

    def read(self, length):
        data = bytes(self.pending[:length])
        del self.pending[:length]
        return data


class Tests(unittest.TestCase):
    def test_strided_transfer_all_formats(self):
        for fmt in Format:
            with self.subTest(fmt=fmt):
                frame = Frame(41, 31, 41 * fmt.bpp + 7, fmt)
                original = bytes((i % 251 for i in range(frame.size)))
                target = Simulator(frame, original)
                client = Client(target)
                self.assertEqual(client.download(), frame.extract(original, frame.whole))
                rect = (3, 5, 37, 23)
                size = frame.validate(rect)
                data = bytes((255 - i % 256 for i in range(size)))
                client.upload(rect, data)
                self.assertEqual(client.download(rect), data)
                expected = bytearray(original)
                frame.insert(expected, rect, data)
                self.assertEqual(target.memory, expected)
                # Independent check: every byte outside affected rows is preserved.
                changed = {i for row in frame.rows(rect) for i in range(row.start, row.stop)}
                self.assertTrue(all(b == original[i] for i, b in enumerate(target.memory)
                                    if i not in changed))

    def test_single_pixel_edges(self):
        frame = Frame(4, 3, 10, Format.RGB565)
        target = Simulator(frame)
        client = Client(target)
        client.upload((3, 2, 1, 1), b"\x12\x34")
        self.assertEqual(client.download((3, 2, 1, 1)), b"\x12\x34")
        self.assertEqual(target.memory[26:28], b"\x12\x34")

    def test_bounds_and_length(self):
        frame = Frame(4, 3, 8, Format.RGB565)
        target = Simulator(frame)
        client = Client(target)
        for rect in [(0, 0, 0, 1), (-1, 0, 1, 1), (3, 2, 2, 1), (0, 3, 1, 1)]:
            with self.assertRaises(ValueError):
                client.download(rect)
        with self.assertRaises(ValueError):
            client.upload((0, 0, 1, 1), b"x")
        self.assertEqual(target.memory, bytes(frame.size))

    def test_corrupt_upload_not_committed(self):
        frame = Frame(40, 40, 80, Format.RGB565)
        target = Simulator(frame)
        target.write(b"W" + REGION.pack(*frame.whole))
        self.assertEqual(target.read(1), b"\0")
        target.write(packet(b"x" * CHUNK))
        self.assertEqual(target.read(1), b"\0")
        target.write(b"y" * CHUNK + bytes(4))
        self.assertEqual(target.read(1), b"\x02")
        self.assertEqual(target.memory, bytes(frame.size))

    def test_fragmented_commands(self):
        frame = Frame(2, 2, 4, Format.RGB565)
        target = Simulator(frame)
        for byte in b"W" + REGION.pack(*frame.whole):
            target.write(bytes([byte]))
        self.assertEqual(target.read(1), b"\0")
        for byte in packet(b"12345678"):
            target.write(bytes([byte]))
        self.assertEqual(target.read(1), b"\0")
        self.assertEqual(Client(target).download(), b"12345678")

    def test_legacy_crop_and_upload_refusal(self):
        target = Legacy()
        client = Client(target)
        rect = (3, 8, 2, 3)
        data = client.download(rect)
        expected = b"".join(target.memory[(y*480+3)*2:(y*480+5)*2] for y in range(8, 11))
        self.assertEqual(data, expected)
        self.assertEqual(target.commands.count(b"N"), 750)
        with self.assertRaisesRegex(ValueError, "read-only"):
            client.upload(rect, data)
        self.assertNotIn(b"W", target.commands)

    def test_alpha_and_matte(self):
        image = Image.new("RGBA", (1, 1), (255, 0, 0, 0))
        self.assertEqual(encode_image(image, Format.RGB565), b"\0\0")
        self.assertEqual(encode_image(image, Format.RGB565, (255, 255, 255)), b"\xff\xff")
        data = encode_image(image, Format.ARGB8888)
        self.assertEqual(data, b"\0\0\xff\0")
        self.assertEqual(decode_image(data, 1, 1, Format.ARGB8888).getpixel((0, 0)),
                         (255, 0, 0, 0))

    def test_fullscreen_orientation_and_matte(self):
        image = Image.new("RGB", (800, 450), "red")
        image.paste("blue", (0, 0, 400, 450))
        frame = Frame(480, 800, 960, Format.RGB565)
        rendered = prepare_fullscreen(image, frame)
        self.assertEqual(rendered.size, (480, 800))
        self.assertEqual(rendered.getpixel((240, 100)), (0, 0, 255, 255))
        self.assertEqual(rendered.getpixel((240, 700)), (255, 0, 0, 255))
        self.assertEqual(rendered.getpixel((0, 400)), (0, 0, 0, 255))
        landscape = Frame(800, 480, 1600, Format.RGB565)
        native = prepare_fullscreen(image, landscape)
        self.assertEqual(native.getpixel((100, 240)), (0, 0, 255, 255))
        self.assertEqual(native.getpixel((700, 240)), (255, 0, 0, 255))
        self.assertEqual(native.getpixel((400, 0)), (0, 0, 0, 255))

    def test_fullscreen_tiled_readback(self):
        class BoundedClient(Client):
            def upload(self, rect, data, frame=None):
                self.assert_limit(len(data))
                super().upload(rect, data, frame)

            @staticmethod
            def assert_limit(size):
                if size > UPLOAD_LIMIT:
                    raise AssertionError("oversized transaction")

        for width, height, strips in ((480, 800, 24), (800, 480, 24)):
            with self.subTest(width=width):
                frame = Frame(width, height, width * 2, Format.RGB565)
                target = Simulator(frame)
                client = BoundedClient(target)
                image = prepare_fullscreen(Image.new("RGB", (1080, 607), "green"), frame)
                expected = encode_image(image, frame.format)
                progress = []
                client.upload_tiled(frame.whole, expected, frame,
                                    lambda first, last: progress.append((first, last)))
                self.assertEqual(len(progress), strips)
                self.assertEqual(progress[0][0], 0)
                self.assertEqual(progress[-1][1], height - 1)
                self.assertEqual(client.download(), expected)

    def test_tiled_offset_and_padding(self):
        frame = Frame(200, 200, 405, Format.RGB565)
        target = Simulator(frame, bytes([123]) * frame.size)
        client = Client(target)
        rect = (3, 5, 194, 190)
        data = bytes([55]) * frame.validate(rect)
        expected = bytearray(target.memory)
        frame.insert(expected, rect, data)
        client.upload_tiled(rect, data, frame)
        self.assertEqual(target.memory, expected)

    def test_comparison(self):
        report, mask = compare(b"\0\0\x12\x34", b"\0\0\0\0", 2, 1, Format.RGB565)
        self.assertEqual(report["different_pixels"], 1)
        self.assertEqual(report["bounding_box"], [1, 0, 1, 0])
        self.assertEqual(list(mask.tobytes()), [0, 255])


if __name__ == "__main__":
    unittest.main()

