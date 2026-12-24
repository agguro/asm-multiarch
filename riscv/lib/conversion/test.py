"""Compare the guarded buffer and returned span with Python number formatting."""
import random
import struct
import subprocess
import sys
import tempfile

rng = random.Random(64)
values = [10**k + delta for k in range(20) for delta in (-1, 0, 1)]
values += [2**64 - 1] + [rng.getrandbits(64) for _ in range(512)]
expected = bytearray()
with tempfile.TemporaryFile() as data:
    for value in values:
        digits = str(value).encode()
        for capacity in range(23):
            data.write(struct.pack("<QQ", value, capacity))
            short = len(digits) > capacity
            count = min(capacity, len(digits))
            buf = bytearray([255] * 24)
            buf[1+capacity-count:1+capacity] = digits[len(digits)-count:]
            expected.extend(struct.pack("<QQQ", short, capacity-count, count) + buf)
    data.seek(0)
    result = subprocess.run([sys.argv[1], "-L", *sys.argv[2:]], stdin=data,
                            capture_output=True, timeout=10, check=True, env={})
    assert result.stdout == expected and not result.stderr
print(len(expected)//48, "decimal records passed")

expected.clear()
with tempfile.TemporaryFile() as data:
    for value in values + [16**k + d for k in range(16) for d in (-1, 0, 1)]:
        digits = f"{value:X}".encode()
        for capacity in range(23):
            data.write(struct.pack("<QQ", value, capacity))
            short = len(digits) + 2 > capacity
            result = digits[max(0, len(digits)-capacity):] if short else b"0x" + digits
            buf = bytearray([255] * 24)
            buf[1+capacity-len(result):1+capacity] = result
            count = capacity if short else len(result)
            expected.extend(struct.pack("<QQQ", short, capacity-count, count) + buf)
    data.seek(0)
    result = subprocess.run([sys.argv[1], "-L", *sys.argv[2:], "hex"], stdin=data,
                            capture_output=True, timeout=10, check=True, env={})
    assert result.stdout == expected and not result.stderr
print(len(expected)//48, "hexadecimal records passed")

expected.clear()
with tempfile.TemporaryFile() as data:
    for value in values + [1 << k for k in range(64)]:
        for mode in [*range(-2, 66), 2**32 + 1, 2**63 - 1]:
            data.write(struct.pack("<Qq", value, mode))
            invalid = not -1 <= mode <= 64
            width = 0 if invalid else mode if mode > 0 else max(1, value.bit_length())
            offset = 0 if invalid else 64 - width
            buf = bytearray([255] * 72)
            if not invalid:
                buf[1:66] = f"{value:064b}\0".encode()
            expected.extend(struct.pack("<QQQ", invalid, offset, width) + buf)
    data.seek(0)
    result = subprocess.run([sys.argv[1], "-L", *sys.argv[2:], "binary", "suffix"],
                            stdin=data, capture_output=True, timeout=10, check=True, env={})
    assert result.stdout == expected and not result.stderr
print(len(expected)//96, "binary records passed")
