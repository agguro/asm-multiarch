"""Check scratch-preserving register hexadecimal formatters."""
import ctypes as c
from pathlib import Path
import random
import struct
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
probe = c.CDLL(str(Path('build/format_probe.so').resolve()))
word = c.c_uint64
probe.format_probe.argtypes = [word, word, word, c.c_void_p, c.POINTER(word)]
out = (word * 4)()
flags = [set(line.split()) for line in Path('/proc/cpuinfo').read_text().splitlines()
         if line.startswith('flags')]
rng = random.Random(16)
smoke = 'smoke' in sys.argv
for prefix, width in zip(("nibble", "byte", "word", "dword", "qword"), (4, 8, 16, 32, 64)):
    fn = getattr(module, prefix + "bin2hexascii")
    if width == 64 and not (flags and all("sse4_1" in f for f in flags)):
        print(fn.__name__, "HARDWARE_REQUIRED SSE4.1")
        continue
    cases = [0, 9, 10, 2**width - 1]
    if not smoke:
        if width <= 16:
            cases = range(2**width)
        else:
            cases += [rng.getrandbits(width) for _ in range(4096)]
    for n in cases:
        value = n | (rng.getrandbits(64 - width) << width)
        if probe.format_probe(value, 0, 0, fn, out):
            raise AssertionError('DF')
        expected = f'{n:0{width//4}X}'.encode()
        if width == 64:
            actual = struct.pack('>QQ', out[2], out[0])
        else:
            actual = out[0].to_bytes(width // 4, 'big')
        if actual != expected:
            raise AssertionError((width, n, actual, expected))
    print(fn.__name__, len(cases), 'passed')
