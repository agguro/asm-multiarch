"""Compare significant-bit rotation with a string model and a circle."""
import ctypes
from pathlib import Path
import subprocess
import sys
import tempfile

binary, library = (Path(arg).resolve() for arg in sys.argv[1:])
rotate = ctypes.CDLL(str(library)).Rotatenbitsleft
rotate.argtypes = [ctypes.c_uint64]
rotate.restype = ctypes.c_uint64
values = set(range(257))
for bit in range(64):
    values.update([(1 << bit) - 1, 1 << bit, (1 << bit) + 1])
values.add((1 << 64) - 1)
for n in values:
    bits = f"{n:b}"
    result = rotate(n)
    assert result == int(bits[1:] + bits[0], 2), n
    if 0 < n <= 256:
        circle = list(range(1, n + 1))
        while len(circle) > 1:
            circle.append(circle.pop(0))
            circle.pop(0)
        assert result == circle[0]
print(len(values), "distinct rotations")
with tempfile.TemporaryDirectory() as work:
    result = subprocess.run([binary], cwd=work, env={}, capture_output=True, timeout=1, check=True)
    assert result.stdout == b"This program must be viewed in a debugger.\n" and not result.stderr
    with open(binary, "rb") as readonly:
        assert subprocess.run([binary], cwd=work, env={}, stdout=readonly, timeout=1).returncode == 1
