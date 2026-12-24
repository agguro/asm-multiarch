"""Check aligned AVX calls including exact aliasing and neighboring bytes."""
import ctypes as c
from pathlib import Path
import random
import sys

flags = [line.split() for line in Path("/proc/cpuinfo").read_text().splitlines()
         if line.startswith("flags")]
if not flags or not all("avx" in line for line in flags):
    sys.exit("AVX unavailable, no execution")
add = c.CDLL(sys.argv[1]).AddArrays
add.argtypes = [c.POINTER(c.c_float)] * 3
add.restype = None
storage = c.create_string_buffer(256)
base = (c.addressof(storage) + 63) & -32
arrays = [(c.c_float * 8).from_address(base + 64 * i) for i in range(3)]
rng = random.Random(123)
for dest in arrays:
    for _ in range(100):
        for array in arrays:
            array[:] = [rng.uniform(-1e4, 1e4) for i in range(8)]
        expected = [c.c_float(a + b).value for a, b in zip(*arrays[:2])]
        before = bytearray(storage.raw)
        offset = c.addressof(dest) - c.addressof(storage)
        before[offset:offset+32] = bytes((c.c_float * 8)(*expected))
        add(dest, *arrays[:2])
        assert storage.raw == before
print(sys.argv[1], "300 aligned sums including aliases and guards passed")
