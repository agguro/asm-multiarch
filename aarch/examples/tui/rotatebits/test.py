"""Use string slicing, independent of the assembly carry/mask operations."""
import subprocess
import sys

_, binary, variant, qemu, root = sys.argv
if variant == "archive":
    word = f"{10856:b}"
    rotated = word[1:] + word[0]
    expected = f"{word:0>64}\n{rotated:0>64}\n"
else:
    word = f"{0xff64:b}"[-6:]
    sign, field = word[:1], word[1:]
    expected = (f"Original:       {word}\n"
                f"Rotate 3 Left:  {sign}{field[3:]}{field[:3]}\n"
                f"Rotate 2 Right: {sign}{field[-2:]}{field[:-2]}\n")
assert subprocess.check_output([qemu, "-L", root, binary], timeout=3) == expected.encode()
with open("/dev/full", "wb") as full:
    assert subprocess.run([qemu, "-L", root, binary], stdout=full, timeout=3).returncode == 1
print(binary, "bit strings and failed output passed")
