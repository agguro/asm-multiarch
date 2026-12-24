"""Replay the two independent event traces and check every callback."""
import subprocess
import sys

binary = sys.argv[1]
expected = ""
for label, states in [("a", [1, 0, 0, 1, 1]), ("b", [1, 0, 1, 0, 0])]:
    previous = 0
    for value in states:
        if previous != value:
            expected += f"bit {label} has changed - "
        expected += f"bit {label} is " + ("set\n" if value else "reset\n")
        previous = value
result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], check=True, capture_output=True, timeout=2, text=True)
assert result.stdout == expected and not result.stderr, result
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], stdout=full, timeout=2).returncode == 1
print(binary, "17 callbacks, the change flag in a1, Get and failed output passed")
