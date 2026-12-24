"""Check both conventions and demonstrate a two-bit error passing parity."""
import ctypes as c
from pathlib import Path
import subprocess
import sys

binary = Path(sys.argv[1])
mode = binary.parent.name
lib = c.CDLL(sys.argv[2])
for fn in [lib.checkparitybit, lib.checkparity, lib.checkparity63]:
    fn.argtypes = [c.c_uint64, c.c_uint32]
    fn.restype = c.c_uint32
for variant in [0, 1]:
    for word in range(256):
        expected = word.bit_count() % 2 == variant
        assert lib.checkparitybit(word, variant) == lib.checkparity(word, variant) == expected
        for shift in range(0, 64, 8):
            assert lib.checkparity63(word << shift, variant) == expected
    for bit in range(63):
        word = (variant << 63) | (1 << bit)
        assert not lib.checkparity63(word, variant)
        assert lib.checkparity63(word ^ (1 << 63), variant)
assert lib.checkparitybit(0x6f, 0) and lib.checkparitybit(0x3f, 0)
if mode == "byte":
    expected = ""
    for byte in [0x6e, 0x6f]:
        expected += f"checking {byte:08b}...\n"
        for variant, name in enumerate(["EVEN", "ODD"]):
            expected += f"for parity variant {name}: result: "
            expected += "data seems ok.\n" if byte.bit_count() % 2 == variant else "data is definitely wrong.\n"
else:
    expected = "The parity bit is " + ("not 0.\n" if mode == "even" else "1.\n")
result = subprocess.run([binary], check=True, capture_output=True, timeout=2, text=True)
assert result.stdout == expected and not result.stderr, result
with open("/dev/full", "wb") as full:
    assert subprocess.run([binary], stdout=full, timeout=2).returncode == 1
print(binary, "byte, quadword, two-bit error and display tests passed")
