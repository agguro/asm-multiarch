"""Compare each decoder to independently generated valid decimal integers."""
import ctypes as c
from pathlib import Path
import random
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
probe = c.CDLL(str(Path('build/format_probe.so').resolve())).format_probe
word = c.c_uint64
probe.argtypes = [word, word, word, c.c_void_p, c.POINTER(word)]
out = (word * 4)()
flags = [set(line.split()) for line in Path('/proc/cpuinfo').read_text().splitlines()
         if line.startswith('flags')]
rng = random.Random(128)
legacy = dict(zip((4, 8, 16, 32, 64), ('nibble', 'byte', 'word', 'dword', 'qword')))
variants = [(width, prefix + 'bcd2bin') for width, prefix in legacy.items()]
if 'legacy' not in sys.argv:
    variants += [(w, 'bcd2bin_uint' + str(w)) for w in (*legacy, 128)]
    for value in range(13):
        if module.nibblebcd2bin_adjust(value) != value - 3 * (value >= 5):
            raise AssertionError(('adjust', value))
for width, symbol in variants:
    fn = getattr(module, symbol)
    if width == 128 and not (flags and all('avx2' in f for f in flags)):
        print(fn.__name__, 'HARDWARE_REQUIRED AVX2')
        continue
    digits = width // 4
    limit = 10 ** digits
    cases = [0, 1, limit - 1]
    if 'smoke' not in sys.argv:
        if width <= 16:
            cases = range(limit)
        else:
            cases += [10**i + k for i in range(1, digits) for k in (-1, 0, 1)]
            cases += [rng.randrange(limit) for _ in range(4096)]
            if width == 128:
                cases += [2**64 + k for k in (-1, 0, 1)]
    for n in cases:
        packed = int(str(n), 16)
        if width == 128:
            high, low = divmod(packed, 2**64)
        else:
            high = packed | (rng.getrandbits(64 - width) << width)
            low = 0
        if probe(high, low, 0, fn, out):
            raise AssertionError('DF')
        result = out[0] + (out[2] << 64 if width == 128 else 0)
        if result != n:
            raise AssertionError((width, n, result))
    print(fn.__name__, len(cases), 'passed')
