"""Check formatting only: timestamp samples may repeat."""
import re
import subprocess
import sys

pattern = re.compile(rb"[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}\n")
for _ in range(16):
    assert pattern.fullmatch(subprocess.check_output([sys.argv[3], "-L", sys.argv[4], sys.argv[1]], timeout=3))
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[3], "-L", sys.argv[4], sys.argv[1]], stdout=full, timeout=3).returncode == 1
print(sys.argv[1], "16 layouts and failed output passed")
