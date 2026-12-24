"""Check the archive trace and all eight sets of event slots."""
from pathlib import Path
import subprocess
import sys

binary = Path(sys.argv[1])
expected = "bit has changed\n" * 3
changed = "databus has changed\n"
if binary.parent.name == "events":
    expected += ("".join(changed + s + "\n" for s in ["set", "reset", "set", "reset"])
                 + "reset\n") * 8
else:
    expected += changed * 3
result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], check=True, capture_output=True, timeout=2, text=True)
assert result.stdout == expected and not result.stderr, result
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], stdout=full, timeout=2).returncode == 1
print(binary, len(expected.splitlines()), "callbacks and failed output passed")
