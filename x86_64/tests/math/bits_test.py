"""Check counts and signed windows against a bit-string rotation oracle."""
import ctypes as c
from pathlib import Path
import random
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
word = c.c_uint64
for fn, argc in [(module.nlz, 1), (module.popcount, 2), (module.srol, 3), (module.sror, 3)]:
    fn.argtypes = [word] * argc
    fn.restype = word
flags = [set(line.split()) for line in Path('/proc/cpuinfo').read_text().splitlines()
         if line.startswith('flags')]
rng = random.Random(64)
mask = 2**64 - 1
values = [0, 1, mask, 0xabcdef0123456789]
smoke = 'smoke' in sys.argv
if not smoke:
    values += [v for i in range(64) for v in (1 << i, mask ^ (1 << i))]
    values += [rng.getrandbits(64) for _ in range(2048)]
if flags and all('popcnt' in f for f in flags):
    for n in values:
        expected = 64 - n.bit_length()
        if module.nlz(n) != expected:
            raise AssertionError(('nlz', n))
        for bit in (0, 1, mask):
            if module.popcount(n, bit) != f'{n:064b}'.count('1' if bit else '0'):
                raise AssertionError(('popcount', n, bit))
    print('nlz', len(values), 'popcount', 3 * len(values), 'passed')
else:
    print('HARDWARE_REQUIRED POPCNT')

count = 0
for width in ([8, 64] if smoke else [*range(66), mask]):
    for n in values[:4] + [rng.getrandbits(64) for _ in range(32)]:
        for shift in (0, 1, 2, 63, 64, 65, mask, rng.getrandbits(64)):
            for fn, direction in [(module.srol, 1), (module.sror, -1)]:
                expected = n
                if 2 <= width <= 64:
                    bits = f'{n:064b}'
                    prefix, body = bits[:65-width], bits[65-width:]
                    k = direction * shift % len(body)
                    expected = int(prefix + body[k:] + body[:k], 2)
                if fn(n, width, shift) != expected:
                    raise AssertionError((fn.__name__, n, width, shift))
                count += 1
print('rotations', count, 'passed')

module.xorshift_step.argtypes = [word]
module.xorshift_step.restype = word
for n in values:
    state = n ^ ((n << 13) & mask)
    state ^= state >> 17
    state ^= (state << 5) & mask
    if module.xorshift_step(n) != state:
        raise AssertionError(('xorshift_step', n))
print('xorshift_step', len(values), 'passed')
