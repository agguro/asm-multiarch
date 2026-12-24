"""Check packed digits separately from the debugger-only display."""
import ctypes
from pathlib import Path
import random
import subprocess
import sys
import tempfile

binary, probe = (Path(arg).resolve() for arg in sys.argv[1:])
convert = ctypes.CDLL(str(probe)).Bin2bcd
convert.argtypes = [ctypes.c_uint64]
convert.restype = ctypes.c_uint64
rng = random.Random(52)
values = list(range(10000))
for width in range(1, 17):
    values.extend([10 ** (width - 1), 10 ** width - 1])
    values.extend(rng.randrange(10 ** (width - 1), 10 ** width) for _ in range(100))
for value in values:
    packed = int(str(value), 16)
    assert convert(value) == packed, value
for value in (10 ** 16, 10 ** 16 + 1, 2 ** 63, 2 ** 64 - 1):
    assert convert(value) == int(str(value)[-16:], 16)
with tempfile.TemporaryDirectory() as work:
    result = subprocess.run([binary], cwd=work, env={}, capture_output=True, timeout=1, check=True)
    assert result.stdout == b"This program must be viewed in a debugger.\n" and not result.stderr
    with open(binary, "rb") as readonly:
        assert subprocess.run([binary], cwd=work, env={}, stdout=readonly, timeout=1).returncode == 1
