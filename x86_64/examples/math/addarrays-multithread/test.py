"""Check pthread partitioning, timing, all scalar tails and output failures."""
import ctypes as c
import os
from pathlib import Path
import re
import subprocess
import sys

binary = Path(sys.argv[1])
flags = [line.split() for line in Path("/proc/cpuinfo").read_text().splitlines()
         if line.startswith("flags")]
if not flags or not all("avx2" in line for line in flags):
    sys.exit("AVX2 unavailable, runtime skipped")

cpus = os.sysconf("SC_NPROCESSORS_ONLN")
threads = min(128, max(1, cpus // 2))
q, r = divmod(1000000, threads)
out = subprocess.check_output([binary], text=True, timeout=4)
assert re.sub(r"Execution Time: \d+\.\d{9} seconds\n", "", out, count=1) == (
    f"CPUs detected: {cpus}. Spawning {threads} threads.\n"
    f"Workload: {q} per thread (Last: {q+r}). Total: 1000000 floats.\n"
    "Verification:\n  First element: 4.00\n  Last element:  4.00\n"
    "Multi-threaded AVX2 processing complete.\n")
assert "Execution Time:" in out
with open("/dev/full", "wb") as stream:
    assert subprocess.run([binary], stdout=stream, timeout=4).returncode == 1

lib = c.CDLL(str(binary.with_name("worker.so")))
fill = lib.generate_data
fill.argtypes = [c.c_void_p, c.c_size_t, c.c_float]
fill.restype = None
worker = lib.avx2_thread_bridge
worker.argtypes = [c.c_void_p]
worker.restype = c.c_void_p
for n in range(34):
    left, right, dest = [(c.c_float * (n+2))() for _ in range(3)]
    def start(array):
        return c.addressof(array) + 4
    fill(start(left), n, -3.25)
    assert left[:] == [0] + [-3.25]*n + [0]
    right[1:n+1] = range(n)
    args = (c.c_size_t * 4)(start(dest), start(left), start(right), n)
    assert worker(args) is None
    assert dest[:] == [0] + [i-3.25 for i in range(n)] + [0]
print(binary, threads, "threads, million sums, failed output and 34 guarded tails passed")
