"""Put each input at a page end and compare all output limbs to decimal text."""
import ctypes as c
import mmap
from pathlib import Path
import random
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
convert = module.bin2bcdP_big
convert.argtypes = [c.c_uint64, c.c_void_p, c.c_void_p]
convert.restype = c.c_uint64
page = mmap.PAGESIZE
region = mmap.mmap(-1, 2 * page)
base = c.addressof(c.c_char.from_buffer(region))
protect = c.CDLL(None).mprotect
protect.argtypes = [c.c_void_p, c.c_size_t, c.c_int]
if protect(base + page, page, 0):
    sys.exit('guard page failed')
for invalid in [0, 2**32, 2**64 - 1]:
    if convert(invalid, None, None):
        raise AssertionError(invalid)
rng = random.Random(155)
count = 3
sizes = [1, 4, 32] if 'smoke' in sys.argv else [*range(1, 66), 128, 257]
for size in sizes:
    extent = 8 * ((size * 155 + 1023) // 1024)
    output = c.create_string_buffer(extent + 18)
    values = [0, 1, (1 << (size * 8)) - 1]
    if 'smoke' not in sys.argv:
        values.extend(rng.getrandbits(size * 8) for _ in range(24))
    for value in values:
        src = value.to_bytes(size, 'little')
        region[page-size:page] = src
        output.raw = b'!' * len(output)
        low = convert(size, base + page - size, c.addressof(output) + 9)
        expected = int(str(value), 16).to_bytes(extent, 'little')
        if (output.raw != b'!' * 9 + expected + b'!' * 9 or
                low != int.from_bytes(expected[:8], 'little') or
                region[page-size:page] != src):
            raise AssertionError((size, value))
        count += 1
print('bin2bcdP_big', count, 'passed')
