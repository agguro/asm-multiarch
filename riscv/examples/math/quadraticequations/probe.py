"""Call the fraction object's standalone modes through their relative slots."""
import struct
import subprocess
import sys
import tempfile

for a, b, mode, text in [(6, 4, -1, "3/2"), (6, 4, -2, "+3/2"),
                        (-6, 4, -1, "-3/2"), (6, -4, -2, "-3/2"),
                        (0, 3, -1, "0/1"), (-2**63, -2**63, -1, "1/1"),
                        (-2**63, 1, -1, "-9223372036854775808/1"),
                        (1, 0, -1, "")]:
    with tempfile.TemporaryFile() as f:
        f.write(struct.pack("<qqq", a, b, mode))
        f.seek(0)
        run = subprocess.run([sys.argv[1], "-L", *sys.argv[2:]], stdin=f, env={},
                             capture_output=True, timeout=2)
        assert run.returncode == int(b == 0) and run.stdout == text.encode() and not run.stderr
print("eight standalone fraction cases passed")
