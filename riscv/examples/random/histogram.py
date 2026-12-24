"""Check the entire sample and reconstruct all nine frequency rows."""
from pathlib import Path
import subprocess
import sys

binary = Path(sys.argv[1])
result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], check=True, capture_output=True, timeout=2, text=True)
assert not result.stderr
line, rows = result.stdout.split("\n", 1)
draws = line.split(",")
assert len(draws) == 255 and set(draws) <= set("123456789")
assert rows == "".join(f"number of generated {n}'s : {draws.count(n)}\n" for n in "123456789")
if binary.parent.name == "fixture":
    mask = 2**64 - 1
    expected = []
    initial = 0xfedcba9876543210
    word = initial
    for i in range(255):
        if binary.name == "congruentialrng":
            word = (69069 * word + 362437) & mask
        else:
            assert binary.name == "xorshift"
            word = initial + i
            word ^= (word << 13) & mask
            word ^= word >> 17
            word ^= (word << 5) & mask
        expected.append(str(word % 9 or 9))
    assert draws == expected
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], stdout=full, timeout=2).returncode == 1
print(binary, "255 draws, nine frequency rows and failed output passed")
