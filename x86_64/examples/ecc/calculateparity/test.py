"""Compare complete display lines and check XOR folding at every position."""
import ctypes as c
from pathlib import Path
import subprocess
import sys

binary = Path(sys.argv[1])
value = 0x0123456789abcdef
if binary.parent.name == "odd":
    value ^= 1 << 63
kind = ("even", "odd")[value.bit_count() % 2]
result = subprocess.run([binary], check=True, capture_output=True, timeout=2, text=True)
assert result.stdout == f"{value:064b} has parity {kind}.\n" and not result.stderr
with open("/dev/full", "wb") as full:
    assert subprocess.run([binary], stdout=full, timeout=2).returncode == 1
fold = c.CDLL(sys.argv[2]).parity64
fold.argtypes = [c.c_uint64]
fold.restype = c.c_uint64
for shift in [0, 16, 32, 48]:
    for word in range(65536):
        assert fold(word << shift) == word.bit_count() % 2
assert fold(2**64 - 1) == 0
print(binary, "display, failed write and four exhaustive 16-bit lanes passed")
