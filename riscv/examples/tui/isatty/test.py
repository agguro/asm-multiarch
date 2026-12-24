"""Only synthetic environments, private PTYs and no display."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory() as work:
    os.chdir(work)
    env = dict(HOME=work, XDG_RUNTIME_DIR=work, GDK_BACKEND="x11",
               NO_AT_BRIDGE="1", GSETTINGS_BACKEND="memory", PATH="/usr/bin:/bin",
               LD_BIND_NOW="1")
    master, slave = os.openpty()
    try:
        for extra, console in [
            ({}, False), ({"T": "", "TERM": "linux"}, True),
            ({"TERM": "linux-m"}, True), ({"TERM": "linu"}, False),
            ({"TERMINAL": "linux"}, False), ({"TERM": "xterm"}, False),
        ]:
            run = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary, "TERM=linux", "extra"], stdin=slave,
                                 capture_output=True, env=env | extra, timeout=3, check=True)
            expected = (b"isatty from a 'real' terminal\n" if console else
                        b"isatty from a terminal session on X-server\n")
            assert run.stdout == expected and not run.stderr
        with open(os.devnull, "rb") as readonly:
            assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], stdin=slave, stdout=readonly,
                                  env=env, timeout=3).returncode == 1
    finally:
        os.close(slave)
        os.close(master)
    run = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], input=b"", capture_output=True, env=env, timeout=2)
    assert run.returncode == 1 and not run.stdout and not run.stderr
print(binary, "six TERM cases, failed write and unavailable display passed")
