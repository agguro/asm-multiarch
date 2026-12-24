from collections import Counter
import subprocess
import sys

binary = [sys.argv[2], "-L", sys.argv[3], sys.argv[1]]
output = subprocess.check_output(binary, env={}, timeout=6)
counts = Counter(output.splitlines(keepends=True))
assert set(counts) == {b"Hello from \033[93;1mmain!\033[0m\n",
                       b"Hello from \033[91;1mthread 1!!\033[0m\n",
                       b"Hello from \033[96;1mthread 2!!\033[0m\n"}
assert sum(counts.values()) == 100000
with open("/dev/full", "wb") as stream:
    assert subprocess.run(binary, env={}, stdout=stream, timeout=2).returncode == 1
print(binary, "three writers, 100000 complete lines and failure passed", sorted(counts.values()))
