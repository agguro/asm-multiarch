"""Check both return widths across ignored seed changes."""
import ctypes as c
from pathlib import Path
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
module.init_entropy.argtypes = [c.c_uint64]
module.init_entropy.restype = None
module.get_random_number.argtypes = []
for initial in [0, 42, 2**64-1]:
    module.init_entropy(initial)
    for result, value in [(c.c_uint64, 0xdeadbeefcafebabe), (c.c_uint32, 0xcafebabe)]:
        module.get_random_number.restype = result
        for _ in range(32):
            assert module.get_random_number() == value
print(sys.argv[1], "192 constant dword and quadword returns passed")
