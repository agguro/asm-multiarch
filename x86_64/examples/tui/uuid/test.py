"""Check formatting only: timestamp samples may repeat."""
import re
import subprocess
import sys

pattern = re.compile(rb"[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}\n")
for _ in range(16):
    assert pattern.fullmatch(subprocess.check_output([sys.argv[1]], timeout=1))
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[1]], stdout=full, timeout=1).returncode == 1
