#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Run native ELF against the Python reference firmware over a Linux PTY."""
import errno
import os
from pathlib import Path
import pty
import select
import shutil
import subprocess
import sys
import struct
import tempfile
import threading
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "python"))
from fetch_display import Frame, Format, Simulator, encode_image
from PIL import Image

BIN = Path(__file__).resolve().parent / "build/fetch-display"


class Bounded(Simulator):
    def write(self, data):
        # Actual GFB2 accepts at most 32768 bytes per W transaction.
        request = bytes(self.pending) + data
        if self.mode != "write" and request[:1] == b"W" and len(request) >= 17:
            rect = struct.unpack_from("<IIII", request, 1)
            if self.frame.validate(rect) > 32768:
                raise AssertionError("native client sent oversized W")
        return super().write(data)


class Tests(unittest.TestCase):
    def run_target(self, target, command, *args, expected=0, corrupt=False, executable=BIN):
        master, slave = pty.openpty()
        port = os.ttyname(slave)
        stop = threading.Event()
        errors = []

        def serve():
            try:
                while not stop.is_set():
                    if not select.select([master], [], [], 0.05)[0]:
                        continue
                    data = os.read(master, 8192)
                    if not data:
                        continue
                    target.write(data)
                    reply = target.read(65536)
                    if corrupt and len(reply) > 24:
                        reply = bytes([reply[0] ^ 1]) + reply[1:]
                    while reply:
                        sent = os.write(master, reply[:97])
                        reply = reply[sent:]
            except OSError as exc:
                if exc.errno not in (errno.EIO, errno.EBADF):
                    errors.append(exc)
            except Exception as exc:
                errors.append(exc)

        worker = threading.Thread(target=serve, daemon=True)
        worker.start()
        try:
            result = subprocess.run([executable, command, port, *map(str, args)],
                                    capture_output=True, timeout=30)
        finally:
            stop.set()
            worker.join(timeout=1)
            os.close(slave)
            os.close(master)
        self.assertFalse(errors, errors)
        self.assertEqual(result.returncode, expected, result.stdout + result.stderr)
        return result.stdout.decode()

    def test_info_region_and_full_upload(self):
        for w, h in ((480, 800), (800, 480)):
            frame = Frame(w, h, w * 2, Format.RGB565)
            original = bytes(range(256)) * 3000
            target = Bounded(frame, original)
            with tempfile.TemporaryDirectory() as tmp:
                path = Path(tmp) / "raw"
                self.assertEqual(self.run_target(target, "info"), f"{w} {h} {w*2} RGB565\n")
                # Odd x and short final block.
                rect = (3, 5, 37, 23)
                self.run_target(target, "get", path, *rect)
                self.assertEqual(path.read_bytes(), frame.extract(original, rect))
                payload = b"\x12\x34" * (37 * 23)
                path.write_bytes(payload)
                expected = bytearray(original)
                frame.insert(expected, rect, payload)
                self.assertIn("PASS: 0/851", self.run_target(target, "put", path, *rect))
                self.assertEqual(target.memory, expected)
                # Fullscreen uses many W transactions and full exact readback.
                payload = bytes(reversed(range(256))) * 3000
                path.write_bytes(payload)
                self.assertIn("PASS: 0/384000", self.run_target(target, "put", path))
                self.assertEqual(target.memory, payload)
                self.run_target(target, "get", path)
                self.assertEqual(path.read_bytes(), payload)

    def test_bad_checksum_and_bounds(self):
        frame = Frame(480, 800, 960, Format.RGB565)
        target = Simulator(frame)
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "raw"
            self.run_target(target, "get", path, 0, 0, 10, 10, expected=2, corrupt=True)
            self.assertFalse(path.exists())
            self.run_target(target, "get", path, 4294967295, 0, 1, 1, expected=2)
            self.assertFalse(path.exists())
            path.write_bytes(b"bad")
            self.run_target(target, "put", path, 0, 0, 1, 1, expected=2)
            self.assertEqual(target.memory, bytes(frame.size))

    @unittest.skipUnless(shutil.which("magick") or shutil.which("convert"), "ImageMagick unavailable")
    def test_image_wrapper(self):
        frame = Frame(480, 800, 960, Format.RGB565)
        target = Bounded(frame)
        wrapper = BIN.parent.parent / "fetch-image"
        with tempfile.TemporaryDirectory() as tmp:
            image = Path(tmp) / "wallpaper.png"
            output = Path(tmp) / "capture.png"
            # Exact-size visual image with unequal left/right halves.
            source = Image.new("RGB", (800, 480), "red")
            source.paste("blue", (0, 0, 400, 480))
            source.save(image)
            result = self.run_target(target, "upload", image, executable=wrapper)
            self.assertIn("PASS: 0/384000", result)
            expected = encode_image(source.transpose(Image.Transpose.ROTATE_270), frame.format)
            self.assertEqual(target.memory, expected)
            self.run_target(target, "download", output, executable=wrapper)
            from fetch_display import decode_image
            self.assertEqual(Image.open(output).convert("RGB").tobytes(),
                             decode_image(expected, 480, 800, frame.format).tobytes())

    def test_benchmark_timings(self):
        from benchmark_giga import parse_timings, python_trial, summary
        frame = Frame(480, 800, 960, Format.RGB565)
        target = Bounded(frame)
        data = bytes(range(256)) * 3000
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "raw"
            path.write_bytes(data)
            output = self.run_target(target, "bench-put", path)
            upload, download = parse_timings(output, frame.width * frame.height)
            self.assertGreater(upload, 0)
            self.assertGreater(download, 0)
            self.assertEqual(target.memory, data)
            output = self.run_target(target, "bench-get", path)
            self.assertRegex(output, r"download_ns=[1-9][0-9]*")
            self.assertNotIn("upload_ns=", output)
            self.assertEqual(path.read_bytes(), data)
        client = __import__("fetch_display").Client(target)
        client.connect()
        py_up, py_down = python_trial(client, frame, bytes(frame.size))
        stats = summary([dict(implementation="Python", upload_ns=py_up, download_ns=py_down),
                         dict(implementation="GNU-as", upload_ns=upload, download_ns=download)],
                        frame.size)
        self.assertGreater(stats["GNU-as"]["upload"]["median_mib_per_second"], 0)

    def test_pixel_conversion(self):
        image = Image.new("RGB", (256, 1))
        image.putdata([(i, 255-i, i//2) for i in range(256)])
        with tempfile.TemporaryDirectory() as tmp:
            rgb, raw, decoded = [Path(tmp) / n for n in ("rgb", "raw", "decoded")]
            rgb.write_bytes(image.tobytes())
            subprocess.run([BIN, "pack", rgb, raw], check=True)
            self.assertEqual(raw.read_bytes(), encode_image(image, Format.RGB565))
            subprocess.run([BIN, "unpack", raw, decoded], check=True)
            from fetch_display import decode_image
            self.assertEqual(decoded.read_bytes(),
                             decode_image(raw.read_bytes(), 256, 1, Format.RGB565).tobytes())


if __name__ == "__main__":
    unittest.main()

