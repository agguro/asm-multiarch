"""Exercise both unusual buffer conventions and the register returns."""
import ctypes as c
from pathlib import Path
import random
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
probe = c.CDLL(str(Path('build/format_probe.so').resolve())).format_probe
word = c.c_uint64
probe.argtypes = [word, word, word, c.c_void_p, c.POINTER(word)]
out = (word * 4)()
buf = c.create_string_buffer(48)
dst = c.addressof(buf) + 7
rng = random.Random(64)
for width, symbol in [(n, 'bin2bcdU_uint' + str(n)) for n in (4, 8, 16, 32, 64)] + [
        (8, 'bin2bcd_uint8_unpacked')]:
    fn = getattr(module, symbol)
    limit = 1 << width
    digits = len(str(limit - 1))
    cases = [0, 1, 9, 10, limit - 1]
    if 'smoke' not in sys.argv:
        if width <= 16:
            cases = range(limit)
        else:
            cases.extend(rng.getrandbits(width) for _ in range(4096))
    for n in cases:
        buf.raw = b'!' * len(buf)
        a = n | (rng.getrandbits(64 - width) << width)
        b = dst
        if width == 32:
            src = c.c_uint32(n)
            a, b = dst, c.addressof(src)
        if probe(a, b, 0, fn, out):
            raise AssertionError('DF')
        expected = bytes(map(int, str(n).zfill(digits)[::-1]))
        if width != 64:
            result = out[0] + (out[2] << 64 if width == 32 else 0)
            if result != int.from_bytes(expected, 'little'):
                raise AssertionError((symbol, n, hex(result)))
        if width >= 32 and buf.raw != b'!' * 7 + expected + b'!' * (41-digits):
            raise AssertionError((symbol, n, buf.raw))
    print(symbol, len(cases), 'passed')
