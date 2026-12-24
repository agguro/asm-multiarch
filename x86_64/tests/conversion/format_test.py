"""Check register outputs, exact byte placement and surrounding canaries."""
import ctypes as c
from pathlib import Path
import random
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
probe = c.CDLL(str(Path('build/format_probe.so').resolve())).format_probe
word = c.c_uint64
probe.argtypes = [word, c.c_void_p, word, c.c_void_p, c.POINTER(word)]
output = (word * 4)()
buffer = c.create_string_buffer(97)
base = c.addressof(buffer)
flags = [set(line.split()) for line in Path('/proc/cpuinfo').read_text().splitlines()
         if line.startswith('flags')]
auto = bool(flags) and all(f.intersection({'abm', 'lzcnt'}) for f in flags)
rng = random.Random(64)
values = {0, 1, 9, 10, 15, 16, 2**64 - 1}
if 'smoke' not in sys.argv:
    values.update(n + d for b, k in [(2, 64), (10, 20)]
                  for n in (b**i for i in range(k)) for d in (-1, 0, 1))
    values.update(rng.getrandbits(64) for _ in range(256))
blank = b'!' * len(buffer)
count = 0


def run(fn, mode):
    global count
    buffer.raw = blank
    if probe(value, base + offset, mode, fn, output):
        raise AssertionError('direction flag set')
    count += 1
    return tuple(output)


for value in sorted(values):
    offset = 1 + value % 16
    for fn, digits, prefix in [(module.u64toa, str(value), ''),
                               (module.u64tohex, format(value, 'X'), '0x')]:
        full = (prefix + digits).encode()
        for capacity in range(23):
            status, ptr, size, original = run(fn, capacity)
            short = capacity < len(full)
            written = digits.encode()[max(0, len(digits)-capacity):] if short else full
            end = offset + capacity
            if (original != value or status != short or
                    (not short and (ptr, size) != (base + end - len(full), len(full))) or
                    buffer.raw != blank[:end-len(written)] + written + blank[end:]):
                raise AssertionError((fn.__name__, value, capacity, tuple(output)))
    for mode in [*range(66), -2] + ([-1] if auto else []):
        ptr, _, size, _ = run(module.u64tobin, mode)
        valid = mode not in (65, -2)
        width = (max(1, value.bit_length()) if mode <= 0 else mode) if valid else 0
        expected = blank[:offset] + f'{value:064b}'.encode() + b'\0' + blank[offset+65:]
        if ((ptr, size) != (base + offset + 64 - width if valid else 0, width)
                or buffer.raw != (expected if valid else blank)):
            raise AssertionError(('binary', value, mode, tuple(output)))
print(sys.argv[1], count, 'passed; auto:', 'passed' if auto else 'HARDWARE_REQUIRED')
