"""Check arguments and redraw order using only the private Xlib double."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory() as work:
    for screen in (None, "0", "1"):
        env = dict(LD_LIBRARY_PATH=str(binary.parent), LD_BIND_NOW="1")
        if screen is not None:
            env["SCREEN"] = screen
        run = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=work, env=env,
                             capture_output=True, timeout=4)
        expected = (1, b"", b"") if screen is None else (0, b"XHello, World!"*2, b"S")
        assert (run.returncode, run.stdout, run.stderr) == expected, run
print(binary, "open failure, two screen selections, redraw and keyboard exit passed")
