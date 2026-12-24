"""Check printed values, guarded kernel calls and integer wraparound."""
import ctypes as c
from pathlib import Path
import subprocess
import sys

binary, kind = sys.argv[1:3]
emulated = kind == "avx512" and sys.argv[3:] == ["--sde-skx"]
deadline = 30 if emulated else 2
feature = dict(avx="avx", avx2="avx2", avx512="avx512f", sse="avx", scalar="avx").get(kind)
flags = [line.split() for line in Path("/proc/cpuinfo").read_text().splitlines()
         if line.startswith("flags")]
if feature and not emulated and (not flags or not all(feature in row for row in flags)):
    sys.exit(f"{feature} unavailable, runtime skipped")

title = dict(avx="AVX", avx2="AVX2 Integer", avx512="AVX-512", sse="SSE",
             gpr="GPR Integer Addition", scalar="Scalar Addition", fpu="Legacy FPU (x87)")[kind]
count = dict(avx=8, avx2=8, avx512=16, sse=4, gpr=5, scalar=4, fpu=4)[kind]
expected = title + " Results:\n"
f = c.c_float
for i in range(count):
    n = i + 1
    if kind == "gpr":
        expected += f"  Element [{i}]: {10*n} + {n} = {11*n}\n"
    elif kind in ("scalar", "fpu"):
        expected += f"  Element [{i}]: {n+.5:.2f} + {10*n:.2f} = {11*n+.5:.2f}\n"
    elif kind == "avx2":
        expected += f"  [{i}] = {101*n}\n"
    else:
        a, b = (n, .1) if kind == "avx512" else (1.1*n, 10*n)
        expected += f"  [{i}] = {f(f(a).value + f(b).value).value:f}\n"
expected += dict(avx512="", gpr="GPR Processing complete.\n", fpu="FPU Processing complete.\n",
                 scalar="Processing complete.\n").get(kind, "Done.\n")
assert subprocess.check_output([binary], timeout=deadline) == expected.encode()
with open("/dev/full", "wb") as stream:
    assert subprocess.run([binary], stdout=stream, timeout=deadline).returncode == 1

add = getattr(c.CDLL(str(Path(binary).with_name("kernel.so"))), kind + "_addarrays")
t = dict(gpr=c.c_int64, avx2=c.c_int32).get(kind, f)
counted = kind in ("gpr", "fpu", "scalar")
add.argtypes = [c.POINTER(t)] * 3 + ([c.c_size_t] if counted else [])
add.restype = None
for n in ([0, 1, 7, 33] if counted else [count]):
    buf = c.create_string_buffer(1024)
    address = (c.addressof(buf) + 63) & -32
    if kind != "sse":
        address += c.sizeof(t)
    slots = [(t * n).from_address(address + 320*i) for i in range(3)]
    for dest in slots:
        slots[0][:] = [i - 3.5 if t is f else (1 << (8*c.sizeof(t)-1))-1 for i in range(n)]
        slots[1][:] = [i + 1 for i in range(n)]
        sums = (t * n)(*(a+b for a,b in zip(*slots[:2])))
        before = bytearray(buf.raw)
        offset = c.addressof(dest) - c.addressof(buf)
        before[offset:offset+c.sizeof(sums)] = bytes(sums)
        add(dest, *slots[:2], *([n] if counted else []))
        assert buf.raw == before
print(binary, "output, failed flush, aliases and guards passed")
