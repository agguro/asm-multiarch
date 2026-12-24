"""Both processes may print first. Compare reported IDs across the fork."""
import re
import subprocess
import sys

binary = sys.argv[1]
command = [sys.argv[2], "-L", sys.argv[3], binary]
cases = {b"": 0, b"\n": 0, b"0\n": 0, b"7": 7, b"042\n": 42, b"255\n": 255,
         b"256\n": 0, b"999\n": 231, b"123456": 123, b"0078\n": 7, b"abc\n": 123,
         b"1\x002\n": 1, b"???\n": 129}
for data, code in cases.items():
    p = subprocess.Popen(command, env={}, stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    out, _ = p.communicate(data, timeout=2)
    assert p.returncode == 0
    child = int(re.search(rb" CHILD: My PID is (\d+)\n", out)[1])
    assert child > 0 and child != p.pid
    assert f"PARENT: My PID is {p.pid}\n".encode() in out
    assert f"PARENT: My child's PID is {child}\n".encode() in out
    assert f" CHILD: My parent's PID is {p.pid}\n".encode() in out
    assert b" CHILD: I'm outta here!\n" in out
    assert out.endswith(f"PARENT: My child's exit status is: {code}\nPARENT: I'm outta here!\n".encode())
with open("/dev/full", "wb") as stream:
    assert subprocess.run(command, env={}, input=b"", stdout=stream, timeout=2).returncode == 1
print(binary, len(cases), "PID and exit-status cases and failed output passed")
