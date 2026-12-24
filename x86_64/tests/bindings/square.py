"""Test both the Python consumer and the full-width assembly result."""
from pathlib import Path
import random
import subprocess
import sys

directory = Path(sys.argv[1]).resolve()
mode, variant = directory.parts[-2:]
example = directory.parents[2]
sys.path.insert(0, str(example))
import functions

binary = directory / "libpyfunctions.so.1.0.0"
for suffix in ("", ".1", ".1.0"):
    link = directory / ("libpyfunctions.so" + suffix)
    assert link.is_symlink() and link.resolve() == binary

square = functions.load_square(mode, variant)
rng = random.Random(42)
samples = [0, 1, -1, 65536, 2**32 - 1, 2**32, 2**32 + 3, -(2**63), 2**63 - 1, 2**64 - 1]
for value in samples + [rng.getrandbits(64) for _ in range(4096)]:
    assert square(value) == value * value % (1 << 64)
if (mode, variant) == ("release", "got"):
    assert functions.square(65536) == 1 << 32
run = subprocess.run([sys.executable, "-EB", example / "main.py", mode, variant],
                     cwd=directory, capture_output=True, timeout=2, check=True)
assert run.stdout == b"".join(b"%4d\n" % (i * i) for i in range(1, 11)) and not run.stderr
