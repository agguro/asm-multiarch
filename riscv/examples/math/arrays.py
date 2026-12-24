"""Check printed values, guarded kernel calls and integer wraparound."""
import ctypes as c
from pathlib import Path
import subprocess
import sys

import tempfile

binary, kind, qemu, root = sys.argv[1:]
deadline = 4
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

vector = kind in ("sse", "avx", "avx2", "avx512")
for bits in ((0, 128, 256) if vector else (0,)):
    cpu = f"rv64,v=true,vlen={bits},vext_spec=v1.0" if bits else "rv64,v=false"
    run = [qemu, "-cpu", cpu, "-L", root]
    if vector and not bits:
        for path in (binary, Path(binary).with_name("probe")):
            assert subprocess.run(run + [path], input=b"", timeout=deadline).returncode == 77
        continue
    assert subprocess.check_output(run + [binary], timeout=deadline) == expected.encode()
    with open("/dev/full", "wb") as stream:
        assert subprocess.run(run + [binary], stdout=stream, timeout=deadline).returncode == 1

    t = dict(gpr=c.c_int64, avx2=c.c_int32).get(kind, f)
    counted = kind in ("gpr", "fpu", "scalar")
    offset = dict(gpr=40, sse=32).get(kind, 36)
    out = bytearray()
    with tempfile.TemporaryFile() as records:
        for n in ([0, 1, 7, 33] if counted else [count]):
            for dest in range(3):
                for seed in range(12):
                    buf = bytearray([0xa5]) * 1024
                    buf[:2] = bytes([dest, n])
                    slots = [(t*n).from_buffer(buf, offset + 320*i) for i in range(3)]
                    limit = 1 << (8*c.sizeof(t)-1)
                    slots[0][:] = [(i-3.5)/(seed+1) if t is f else
                                   (limit-1 if seed % 2 else -limit) for i in range(n)]
                    slots[1][:] = [(i+1)*(seed-5) for i in range(n)]
                    records.write(buf)
                    slots[dest][:] = [a+b for a, b in zip(*slots[:2])]
                    out.extend(buf)
        records.seek(0)
        probe = run + [str(Path(binary).with_name("probe"))]
        assert subprocess.check_output(probe, stdin=records, timeout=deadline) == out
    for bad in (b"x", bytes([3])*1024, bytes([0, 34])+bytes(1022)):
        assert subprocess.run(probe, input=bad, timeout=deadline).returncode == 1
    print(binary, "output, failed flush, malformed records and", len(out)//1024, "guarded calls passed")
