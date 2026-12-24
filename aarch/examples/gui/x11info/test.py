"""Check both screen indices, monochrome output and failure without Xlib."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory() as work:
    for screen, width, height, depth in ((None, 0, 0, 0), ("0", 640, 480, 24),
                                         ("1", 800, 600, 16), ("M", 640, 480, 1)):
        env = dict(LD_LIBRARY_PATH=str(binary.parent), LD_BIND_NOW="1")
        if screen is not None:
            env["SCREEN"] = screen
        run = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=work, env=env,
                             capture_output=True, timeout=4, text=True)
        if screen is None:
            assert (run.returncode, run.stdout, run.stderr) == (1, "", ""), run
            continue
        expected = (f"The display is fixture\nWidth : {width}\nHeight : {height}\n"
                    "Connection number is 27\n")
        expected += ("You live in prehistoric times\n\n" if depth == 1 else
                     f"You have got a coloured monitor with depth of {depth}\n")
        assert (run.returncode, run.stdout, run.stderr) == (0, expected, "S"), run
print(binary, "open failure, both screens and depths 1, 16 and 24 passed")
