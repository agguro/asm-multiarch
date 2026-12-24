import io
import pathlib
import struct
import sys
import unittest
import zlib

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "scripts"))
from dump import receive, valid_range


class Port(io.BytesIO):
    def write(self, data):
        return len(data)


class DumpTests(unittest.TestCase):
    def test_ranges(self):
        for addr, length in [(0x1ff09800, 64), (0x1ff00000, 0x1e800),
                             (0x08000000, 0x200000)]:
            self.assertTrue(valid_range(addr, length))
        for addr, length in [(0x1ff1e800, 4), (0x1ff1e7fc, 8),
                             (0x5200201c, 4), (0x1ff00001, 4),
                             (0x08000000, 0), (0x08000000, 2**32)]:
            self.assertFalse(valid_range(addr, length))

    def test_receive(self):
        payload = bytes(range(64))
        reply = b"GIGA-MEMDUMP/1\r\nOK\r\n" + payload
        self.assertEqual(receive(Port(reply + struct.pack("<I", zlib.crc32(payload))),
                                 0x1ff09800, 64), payload)

    def test_bad_crc(self):
        with self.assertRaises(ValueError):
            receive(Port(b"GIGA-MEMDUMP/1\nOK\n" + bytes(68)), 0x1ff09800, 64)

    def test_truncated(self):
        with self.assertRaises(TimeoutError):
            receive(Port(b"GIGA-MEMDUMP/1\nOK\n" + bytes(16)), 0x1ff09800, 64)

    def test_wrong_device(self):
        with self.assertRaises(RuntimeError):
            receive(Port(b"something else\n"), 0x1ff09800, 64)


if __name__ == "__main__":
    unittest.main()
