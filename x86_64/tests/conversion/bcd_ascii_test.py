"""Check packed BCD against decimal text, not the assembly's masks."""
import ctypes as c
from pathlib import Path
import random
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
probe = c.CDLL(str(Path('build/format_probe.so').resolve()))
word = c.c_uint64
probe.format_probe.argtypes = [word, word, word, c.c_void_p, c.POINTER(word)]
probe.vector_probe.argtypes = [c.c_void_p, c.c_void_p, word, c.c_void_p]
probe.vector_probe.restype = None
out = (word * 4)()
flags = [set(line.split()) for line in Path('/proc/cpuinfo').read_text().splitlines()
         if line.startswith('flags')]
rng = random.Random(256)
smoke = 'smoke' in sys.argv
legacy = dict(zip((4, 8, 16, 32, 64), ('nibble', 'byte', 'word', 'dword', 'qword')))
variants = [(width, prefix + 'bcd2ascii') for width, prefix in legacy.items()]
if 'legacy' not in sys.argv:
    variants += [(w, 'bcd2ascii_uint' + str(w)) for w in (*legacy, 128, 256)]
for width, symbol in variants:
    fn = getattr(module, symbol)
    digits = width // 4
    if width > 64:
        isa = 'avx' if width == 128 else 'avx2'
        if not flags or not all(isa in f for f in flags):
            print(width, 'HARDWARE_REQUIRED', isa)
            continue
    limit = 10 ** digits
    cases = [0, 1, limit - 1]
    if not smoke:
        cases = range(limit) if width <= 16 else cases + [
            rng.randrange(limit) for _ in range(1024)]
    for i, n in enumerate(cases):
        text = str(n).zfill(digits)
        if width <= 64:
            value = int(text, 16) | (rng.getrandbits(64 - width) << width)
            if probe.format_probe(value, 0, 0, fn, out):
                raise AssertionError('DF')
            actual = out[0] + ((out[2] << 64) if width == 64 else 0)
            if actual != int.from_bytes(text.encode(), 'big'):
                raise AssertionError((width, text, actual))
        else:
            src = bytes.fromhex(text)
            buf = c.create_string_buffer(128)
            buf.raw = b'!' * 128
            offset = 1 + i % 32
            probe.vector_probe(c.addressof(buf) + offset, src, len(src), fn)
            planes = (text[::2] + text[1::2]).encode()
            if buf.raw != b'!' * offset + planes + b'!' * (128-offset-digits):
                raise AssertionError((width, text, buf.raw))
    print(fn.__name__, len(cases), 'passed')
