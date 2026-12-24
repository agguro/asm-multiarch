"""Check high-word output and retention of the entire 64-bit state."""
import ctypes as c
from pathlib import Path
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
module.init_entropy.argtypes = [c.c_uint64]
module.init_entropy.restype = c.c_uint64
module.get_random_number.argtypes = []
module.get_random_number.restype = c.c_uint64
for initial in [1, 42, 2**32, 2**63, 2**64-1, 0]:
    state = module.init_entropy(initial)
    if initial:
        assert state == initial
    for _ in range(1024):
        state = (69069 * state + 362437) % 2**64
        assert module.get_random_number() == state >> 32
print(sys.argv[1], "6144 high dwords passed")
