"""Check packed/unpacked scalar digits and SIMD lane modulo independently."""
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
probe.vector_probe.restype = None
out = (word * 4)()
flags = [set(line.split()) for line in Path('/proc/cpuinfo').read_text().splitlines()
         if line.startswith('flags')]
rng = random.Random(64)
smoke = 'smoke' in sys.argv
for suffix, width in [('4', 4), ('8', 8), ('16', 16), ('64', 64),
                      ('4.packed', 8), ('8.unpacked', 8), ('8_packed', 8)]:
    fn = getattr(module, 'bin2bcd_uint' + suffix)
    cases = [0, 9, 10, 2**width - 1]
    if not smoke:
        if width <= 16:
            cases = range(2**width)
        else:
            cases += [rng.getrandbits(64) for _ in range(4096)]
            cases += [10**i + k for i in range(1, 20) for k in (-1, 0, 1)]
    for n in cases:
        value = n | (rng.getrandbits(64 - width) << width)
        if probe.format_probe(value, 0, 0, fn, out):
            raise AssertionError('DF')
        result = out[0] + (out[2] << 64 if width == 64 else 0)
        expected = int(str(n), 16)
        if suffix == '8.unpacked':
            expected = int.from_bytes(bytes(map(int, str(n))), 'big')
        if result != expected:
            raise AssertionError((suffix, n, hex(result)))
    print(fn.__name__, len(cases), 'passed')

for width in (128, 256):
    lanes = width // 16
    for suffix in ('', '_table'):
        fn = getattr(module, 'bin2bcd_uint' + str(width) + suffix)
        isa = 'avx' if width == 128 and suffix else 'avx2'
        if not flags or not all(isa in f for f in flags):
            print(fn.__name__, 'HARDWARE_REQUIRED', isa)
            continue
        buf = c.create_string_buffer(48)
        stop = lanes if smoke else 65536
        for start in range(0, stop, lanes):
            values = [(k * 10007 + 13) & 65535 for k in range(start, start + lanes)]
            data = struct.pack('<' + 'H' * lanes, *values)
            expected = struct.pack('<' + 'H' * lanes, *(k % 10 for k in values))
            if width == 128:
                low, high = struct.unpack('<QQ', data)
                if probe.format_probe(high, low, 0, fn, out):
                    raise AssertionError('DF')
                actual = struct.pack('<QQ', out[0], out[2])
            else:
                buf.raw = b'!' * 48
                probe.vector_probe(c.addressof(buf) + 7, data, 32, fn)
                actual = buf.raw
                expected = b'!' * 7 + expected + b'!' * 9
            if actual != expected:
                raise AssertionError((fn.__name__, start))
        print(fn.__name__, stop, 'lanes passed')
