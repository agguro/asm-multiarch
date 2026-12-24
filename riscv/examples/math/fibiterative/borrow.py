"""Feed synthetic times without changing any clock."""
import struct
import subprocess
import sys
import tempfile

for times, expected in [((11, 900000000, 13, 42), b"1.100000042"),
                        ((2, 0, 2, 1), b"0.000000001"),
                        ((1, 42, 1, 42), b"0.000000000"),
                        ((4, 1, 4, 0), b"")]:
    with tempfile.TemporaryFile() as f:
        f.write(struct.pack("<4q", *times))
        f.seek(0)
        run = subprocess.run([sys.argv[1], "-L", *sys.argv[2:]], stdin=f, env={},
                             capture_output=True, timeout=2)
        assert run.returncode == int(not expected) and run.stdout == expected and not run.stderr
print("borrow, padding, zero and backwards time passed")
