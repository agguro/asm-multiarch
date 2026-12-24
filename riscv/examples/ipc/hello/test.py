import subprocess
import sys

binary = [sys.argv[2], "-L", sys.argv[3], sys.argv[1]]
assert subprocess.check_output(binary, env={}, timeout=2) == b"Hello world!\n"
with open("/dev/full", "wb") as stream:
    assert subprocess.run(binary, env={}, stdout=stream, timeout=2).returncode == 1
print(binary, "exact greeting and output failure passed")
