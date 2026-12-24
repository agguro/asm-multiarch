"""Validate historical register order and both vector output layouts."""
import ctypes as c
from pathlib import Path
import random
import struct
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
probe = c.CDLL(str(Path('build/format_probe.so').resolve()))
word = c.c_uint64
probe.format_probe.argtypes = [word, word, word, c.c_void_p, c.POINTER(word)]
probe.vector_probe.argtypes = [c.c_void_p, c.c_void_p, word, c.c_void_p]
probe.hex_pair_probe.argtypes = [c.c_void_p, word, word, c.c_void_p]
probe.vector_probe.restype = probe.hex_pair_probe.restype = None
out = (word * 4)()
flags = [set(line.split()) for line in Path('/proc/cpuinfo').read_text().splitlines()
         if line.startswith('flags')]
rng = random.Random(16)
smoke = 'smoke' in sys.argv
for width in (4, 8, 16, 32, 64):
    fn = getattr(module, 'bin2hexascii_uint' + str(width))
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
            actual = struct.pack('<QQ', out[0], out[2])
        else:
            actual = out[0].to_bytes(width // 4, 'big' if width == 8 else 'little')
        if actual != expected:
            raise AssertionError((width, n, actual, expected))
    print(fn.__name__, len(cases), 'passed')

for width in (128, 256):
    length = width // 8
    for name in ('bin2hexascii_uint%d', 'bin2hexascii_uint%d_table', 'bin2hex_uint%d'):
        fn = getattr(module, name % width)
        isa = 'avx' if width == 128 and name.endswith('_table') else 'avx2'
        if not flags or not all(isa in f for f in flags):
            print(fn.__name__, 'HARDWARE_REQUIRED', isa)
            continue
        buf = c.create_string_buffer(128)
        count = 3 if smoke else 1024
        for i in range(count):
            src = bytes((i + k * 17) & 255 for k in range(length))
            if i >= 256:
                src = rng.getrandbits(width).to_bytes(length, 'little')
            buf.raw = b'!' * 128
            pos = 1 + i % 32
            dst = c.addressof(buf) + pos
            if fn.__name__ == 'bin2hex_uint128':
                probe.hex_pair_probe(dst, *struct.unpack('<QQ', src), fn)
            else:
                probe.vector_probe(dst, src, length, fn)
            expected = src.hex().upper().encode()
            if 'ascii' in name:
                expected = expected[::2] + expected[1::2]
            if buf.raw != b'!' * pos + expected + b'!' * (128-pos-2*length):
                raise AssertionError((fn.__name__, i, buf.raw))
        print(fn.__name__, count, 'passed')
