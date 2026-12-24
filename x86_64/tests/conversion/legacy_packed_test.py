"""Check packed and unpacked results including all twenty qword digits."""
import ctypes as c
from pathlib import Path
import random
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
probe = c.CDLL(str(Path('build/format_probe.so').resolve())).digits_probe
word = c.c_uint64
probe.argtypes = [word, c.c_void_p, c.POINTER(word)]
probe.restype = c.c_int
out = (word * 3)()
rng = random.Random(64)
for prefix, width in zip(('nibble', 'byte', 'word', 'dword', 'qword'), (4, 8, 16, 32, 64)):
    cases = [0, 1, 9, 10, 2**width - 1]
    if 'smoke' not in sys.argv:
        if width <= 16:
            cases = range(2**width)
        else:
            cases.extend(rng.getrandbits(width) for _ in range(4096))
            cases.extend(2**i + k for i in range(1, width) for k in (-1, 0, 1))
    for kind in ('packed', 'unpacked'):
        fn = getattr(module, prefix + 'bin2bcd.' + kind)
        for n in cases:
            value = n | (rng.getrandbits(64 - width) << width)
            if probe(value, fn, out):
                raise AssertionError('DF')
            expected = int(str(n), 16)
            limbs = 2 if width == 64 else 1
            if kind == 'unpacked':
                expected = int.from_bytes(bytes(map(int, str(n))), 'big')
                limbs = 3 if width == 64 else 2 if width == 32 else 1
            result = sum(out[i] << (64*i) for i in range(limbs))
            if result != expected:
                raise AssertionError((fn.__name__, n, hex(result), hex(expected)))
        print(fn.__name__, len(cases), 'passed')
