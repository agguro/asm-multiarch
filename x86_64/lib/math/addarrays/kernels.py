"""Check the combined library on the host's supported execution paths."""
import ctypes as c
from pathlib import Path
import sys

lib = c.CDLL(sys.argv[1])
flags = [line.split() for line in Path("/proc/cpuinfo").read_text().splitlines()
         if line.startswith("flags")]
if not flags or not all("avx2" in line for line in flags):
    sys.exit("AVX2 unavailable for native kernel tests")

for kind, width in (("gpr", 0), ("fpu", 0), ("scalar", 0), ("avx", 8),
                    ("sse", 4), ("avx2", 8), ("avx2_float", 0)):
    add = getattr(lib, "avx2_addarrays_float" if kind == "avx2_float" else kind+"_addarrays")
    add.argtypes = [c.c_void_p]*3 + ([] if width else [c.c_size_t])
    add.restype = None
    item = {"gpr": c.c_int64, "avx2": c.c_int32}.get(kind, c.c_float)
    for count in ([width] if width else range(34)):
        storage = c.create_string_buffer(1024)
        base = (c.addressof(storage)+31) & -16
        left, right, dest = [(item*count).from_address(base+320*i) for i in range(3)]
        left[:] = range(count)
        right[:] = [-3]*count
        if kind == "avx2_float":
            fill = lib.generate_data
            fill.argtypes = [c.c_void_p, c.c_size_t, c.c_float]
            fill.restype = None
            right[:] = [0]*count
            fill(right, count, -3.0)
            assert right[:] == [-3.0]*count
        before = bytearray(storage.raw)
        offset = c.addressof(dest)-c.addressof(storage)
        before[offset:offset+c.sizeof(dest)] = bytes((item*count)(*(i-3 for i in range(count))))
        add(dest, left, right, *([] if width else [count]))
        assert storage.raw == before, (kind, count)
print(sys.argv[1], "eight native exports passed, AVX-512 tested by the SDE driver")
