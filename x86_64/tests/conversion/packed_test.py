"""Check packed double-dabble outputs against decimal strings."""
import ctypes as c
from pathlib import Path
import random
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
probe = c.CDLL(str(Path('build/format_probe.so').resolve())).format_probe
word = c.c_uint64
probe.argtypes = [word, word, word, c.c_void_p, c.POINTER(word)]
out = (word * 4)()
rng = random.Random(64)
for width in (4, 8, 16, 32, 64):
    suffix = 'dword' if width == 32 else 'uint' + str(width)
    fn = getattr(module, 'bin2bcdP_' + suffix)
    limit = 1 << width
    cases = [0, 1, 9, 10, limit - 1]
    if 'smoke' not in sys.argv:
        if width <= 16:
            cases = range(limit)
        else:
            cases += [10**i + k for i in range(1, len(str(limit))) for k in (-1, 0, 1)]
            cases += [rng.getrandbits(width) for _ in range(4096)]
    for n in cases:
        if probe(n | (rng.getrandbits(64 - width) << width), 0, 0, fn, out):
            raise AssertionError('DF')
        result = out[0] + (out[2] << 64 if width == 64 else 0)
        if result != int(str(n), 16):
            raise AssertionError((width, n, hex(result)))
    print(fn.__name__, len(cases), 'passed')
