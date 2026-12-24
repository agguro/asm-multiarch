from pathlib import Path
import resource
import subprocess
import sys

resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
binary = Path(sys.argv[1])
command = [sys.argv[2], "-L", sys.argv[3], binary]
retry = binary.parent.name == "retry"
result = subprocess.run(command, env={}, capture_output=True, timeout=2, check=True)
assert result.stderr == b"Division by zero error\n"
assert result.stdout == (b"terminate program normally\n" if retry else b"")
with open("/dev/full", "wb") as stream:
    assert subprocess.run(command, env={}, stderr=stream, timeout=2).returncode == 1
print(binary, "one explicit SIGFPE, expected continuation and failed diagnostic passed")
