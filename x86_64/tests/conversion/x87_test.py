"""Independent packed bytes, negative zero and unaligned buffer sentinels."""
import ctypes as c
from pathlib import Path
import random
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
encode, decode = module.fpuhextobcd, module.fpubcdtohex
for fn in (encode, decode):
    fn.argtypes = [c.c_void_p, c.c_void_p]
    fn.restype = None
limit = 10**18 - 1
values = [0, 1, -1, 654321, -654321, limit, -limit]
if 'smoke' not in sys.argv:
    rng = random.Random(87)
    values += [rng.randint(-limit, limit) for _ in range(4096)]


def check(fn, source, expected):
    src = c.create_string_buffer(b'!' + source + b'!')
    dst = c.create_string_buffer(b'?' + b'X' * len(expected) + b'?')
    fn(c.addressof(src) + 1, c.addressof(dst) + 1)
    if src.raw != b'!' + source + b'!\0' or dst.raw != b'?' + expected + b'?\0':
        raise AssertionError((fn.__name__, source, dst.raw, expected))


for value in values:
    binary = value.to_bytes(8, 'little', signed=True)
    bcd = bytes.fromhex(f'{abs(value):018d}')[::-1] + bytes([128 if value < 0 else 0])
    check(encode, binary, bcd)
    check(decode, bcd, binary)
check(decode, bytes(9) + b'\x80', bytes(8))
print('x87', len(values) * 2 + 1, 'passed')
