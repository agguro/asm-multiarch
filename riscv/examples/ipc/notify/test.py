"""Only the local test DSO is loaded. Supply no desktop or bus address."""
from pathlib import Path
import subprocess
import sys

binary = Path(sys.argv[1]).resolve()
assert binary.parent.name == "fixture"
app = b"Sample Notification\n"
created = app * 2 + b"Just a test\n"
full = created + b"show\nunref\nuninit\n"
for stage, expected in enumerate([full, app, created + b"uninit\n", full]):
    result = subprocess.run([sys.argv[2], "-L", sys.argv[3], "-E",
                             f"LD_LIBRARY_PATH={binary.parent}", binary],
                            env={"FAIL_AT": str(stage)}, capture_output=True, timeout=3)
    assert (result.returncode, result.stdout, result.stderr) == (int(stage != 0), expected, b""), result
print("notify payload, null arguments, cleanup and three failures passed")
