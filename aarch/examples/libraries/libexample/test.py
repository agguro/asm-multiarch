"""The executable must find its own library and flush redirected stdout."""
from pathlib import Path
import subprocess
import sys
import tempfile

expected = (b"hello, you are in the static library\n"
            b"sharedlib version 1.0.0.0 by agguro residing in .data section of program\n"
            b"sharedlib version 1.0.0.0 by agguro residing in .rodata section of library\n")
binary = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory(dir=binary.parent) as work:
    for env in ({}, {"LD_BIND_NOW": "1"}):
        run = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=work, env=env, capture_output=True, timeout=1)
        assert run.returncode == 0 and run.stdout == expected and not run.stderr, run
    with open("/dev/full", "wb") as full:
        run = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=work, env={}, stdout=full, stderr=subprocess.PIPE, timeout=1)
        assert run.returncode == 1 and not run.stderr, run
print(binary, "lazy and immediate binding, exact output and failure passed")
