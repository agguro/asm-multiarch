"""Synthetic modulo97 vectors shared with the x86 validation suite."""
import struct
import subprocess
import sys
import tempfile

qemu, root, *programs = sys.argv[1:]
records = bytearray()
expected = bytearray()


def case(method, value, data, result, error):
    records.extend(struct.pack("<QQ32s", method+base, value, data))
    expected.extend(struct.pack("<QQ", result, error))


for base in (0, 4):
    for n in (0, 20, 21, 2**64-1):
        case(257, n, b"", 1, 1)
    for n in range(1, 20):
        data = b"9"*n
        case(1, n, data, int(data), 0)
        for size in (n-1, n, n+1):
            case(0, size, data, n, size != n)
        for i in range(n):
            for bad in (b"/", b":", b"\0", b"\xff"):
                case(1, n, data[:i]+bad+data[i+1:], i+1, 1)
    case(0, 0, b"", 0, 0)
    case(1, 10, b"0123456789", 123456789, 0)
    for n in [*range(9700), 2**63, 2**64-1]:
        case(2, n, b"", n % 97, 0)
        suffix = n//100 % 97
        case(3, n, b"", suffix, n % 100 != suffix)

with tempfile.TemporaryFile() as stream:
    stream.write(records)
    for path in programs:
        stream.seek(0)
        assert subprocess.check_output([qemu, "-L", root, path], stdin=stream,
                                       env={}, timeout=10) == expected
        print(path, len(expected)//16, "checks passed")
