"""Check placement, parity equations and minimum code distances."""
import ctypes as c
from itertools import combinations
import subprocess
import sys

encode = c.CDLL(sys.argv[2]).hamming84
encode.argtypes = [c.c_uint8]
encode.restype = c.c_uint32
codes = []
for n in range(256):
    value = encode(n)
    assert 0 <= value <= 255 and value.bit_count() % 2 == 0
    bits = f"{value:08b}"
    assert bits[2] + bits[4:7] == f"{n & 15:04b}", (n, bits)
    for check in [1, 2, 4]:
        assert sum(int(bits[i-1]) for i in range(1, 8) if i & check) % 2 == 0
    if n < 16:
        codes.append(value)
    else:
        assert value == codes[n & 15]
for shift, distance in [(1, 3), (0, 4)]:
    assert min(((a ^ b) >> shift).bit_count() for a, b in combinations(codes, 2)) == distance
expected = ("Hammingcode demo by Agguro - 2012\nDatabits       : 1011\n"
            f"Hamming(7,4)   : {codes[11] >> 1:07b}\nhamming(8,4)   : {codes[11]:08b}\n")
result = subprocess.run([sys.argv[1]], capture_output=True, check=True, timeout=2, text=True)
assert result.stdout == expected and not result.stderr
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[1]], stdout=full, timeout=2).returncode == 1
print(sys.argv[1], "256 inputs, both code distances, output and failed write passed")
