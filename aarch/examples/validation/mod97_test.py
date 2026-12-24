"""Small synthetic payloads only. Compare every possible decimal suffix."""
from pathlib import Path
import subprocess
import sys

binary = Path(sys.argv[1]).resolve()
width = int(sys.argv[2])
rule, command, qemu, root = sys.argv[3:]
count = 0


def run(*args):
    global count
    p = subprocess.run([qemu, "-L", root, binary, *args], env={}, capture_output=True, timeout=4)
    assert p.returncode == 0 and not p.stderr, p
    count += 1
    return p.stdout


usage = run()
assert run("1", "2") == usage
assert f"usage: {command} n (where n = {width} digit ".encode() in usage
assert b"2012" in usage and b"gnu.org/licenses/" in usage
assert (b"Copyright" in usage) == (binary.parent.name == "basics")
bad = b"illegal number\n"
for size in (0, width - 1, width + 1, 21):
    assert run("0"*size) == bad
for i in range(width):
    assert run("0"*i + "/" + "0"*(width-1-i)) == bad
for payload in (0, 1, 96, 97, 98):
    valid = {payload % 97}
    if rule in ("complement", "retry"):
        valid = {97 - payload % 97}
        if rule == "retry":
            valid.add(97 - (payload + 2_000_000_000) % 97)
    else:
        assert rule == "raw"
    for suffix in range(100):
        sample = f"{payload:0{width-2}d}{suffix:02d}"
        assert run(sample) == (b"legal number\n" if suffix in valid else bad), sample
with open("/dev/full", "wb") as stream:
    assert subprocess.run([qemu, "-L", root, binary], stdout=stream, timeout=4).returncode == 1
print(binary, count+1, "checks passed")
