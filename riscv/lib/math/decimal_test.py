"""Check returned spans and entire guarded workspaces against Python integers."""
import random
import subprocess
import sys
import tempfile

rng = random.Random(128)
values = [2**128-1] + [rng.getrandbits(128) for _ in range(512)]
for base, size in [(10, 39), (2, 128)]:
    values += [base**k + d for k in range(size) for d in (-1, 0, 1)]
with tempfile.TemporaryFile() as f:
    f.write(b"".join(n.to_bytes(16, "little") for n in values))
    f.seek(0)
    result = subprocess.run([sys.argv[1], "-L", *sys.argv[2:]], stdin=f, env={},
                            timeout=5, capture_output=True, check=True)
    assert not result.stderr
    assert result.stdout == b"".join(str(n).encode().rjust(40, b"\xff")+8*b"\xff" for n in values)
print(len(values), "variable-width decimal records passed")
