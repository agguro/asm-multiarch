"""Check each process separately without imposing an interleaving."""
import re
import subprocess
import sys
import time

binary = sys.argv[1]
command = [sys.argv[2], "-L", sys.argv[3], binary]
slow = "full" in sys.argv
start = time.monotonic()
p = subprocess.Popen(command + ([] if slow else ["-f"]), env={}, stdout=subprocess.PIPE)
data, _ = p.communicate(timeout=40 if slow else 4)
assert p.returncode == 0
assert time.monotonic() - start >= (30 if slow else .06)
assert data.startswith(b"\033[H\033[2J\033[?25l")
assert data.endswith(b"All children are done, program terminated.\033[H\033[3B\033[?25h")
assert data.count(b"(waiting for children to finish)") == 1
ids = set()
for label, row, count in [(b"Parent", b"1G", 15), (b"Child1", b"1B", 21), (b"Child2", b"2B", 15)]:
    pattern = re.escape(b"\033[H\033[" + row + label) + rb": \[PID:  *(\d+)\] ([01]   |done)\x1b\[H"
    records = re.findall(pattern, data)
    pid = int(records[0][0])
    assert pid > 0 and pid not in ids
    if not ids:
        assert pid == p.pid
    ids.add(pid)
    assert all(int(x) == pid for x, _ in records)
    assert [state.strip() for _, state in records] == [str(i % 2).encode() for i in range(count)] + [b"done"]
with open("/dev/full", "wb") as stream:
    assert subprocess.run([*command, "-f"], env={}, stdout=stream, timeout=2).returncode == 1
print(binary, "full" if slow else "fast", "three PID sequences, final wait and failed write passed")
