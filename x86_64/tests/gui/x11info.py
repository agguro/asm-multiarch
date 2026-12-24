"""Verify the display report without inheriting a live desktop."""
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
if sys.argv[2:3] != ["--worker"]:
    with tempfile.TemporaryDirectory() as home:
        env = dict(HOME=home, PATH="/usr/bin:/bin", LD_BIND_NOW="1")
        run = subprocess.run([binary], cwd=home, env=env, capture_output=True, timeout=1)
        assert run.returncode == 1 and not run.stdout and not run.stderr
        args = "-noreset -screen 0 640x480x24 -screen 1 800x600x16"
        sys.exit(subprocess.call(["xvfb-run", "-a", "-s", args, sys.executable, "-E",
                                  Path(__file__).resolve(), binary, "--worker", *sys.argv[2:]],
                                 env=env, cwd=home))

if not os.environ.get("XAUTHORITY", "").startswith("/tmp/xvfb-run."):
    sys.exit("Use make test")
for screen, (width, height, depth) in enumerate(((640, 480, 24), (800, 600, 16))):
    display = f"{os.environ['DISPLAY']}.{screen}"
    env = dict(os.environ, DISPLAY=display)
    command = [binary]
    if "--callgrind" in sys.argv:
        profile = Path(f"callgrind.{screen}")
        command = ["valgrind", "--quiet", "--tool=callgrind", "--dump-instr=yes",
                   "--collect-jumps=yes", f"--callgrind-out-file={profile}", binary]
    run = subprocess.run(command, env=env, capture_output=True, text=True, timeout=7, check=True)
    assert not run.stderr, run.stderr
    match = re.fullmatch(
        f"The display is {re.escape(display)}\nWidth : {width}\nHeight : {height}\n"
        rf"Connection number is (\d+)\nYou have got a coloured monitor with depth of {depth}\n",
        run.stdout)
    assert match and int(match.group(1)) >= 3, run.stdout
    if "--callgrind" in sys.argv:
        assert "events: Ir" in profile.read_text()
    elif screen == 0 and binary.parent.name == "debug":
        # Exercise only the formatter with synthetic depth 1.
        probe = subprocess.run(["gdb", "-nx", "-batch", "-ex", "break print_depth", "-ex", "run",
                                "-ex", "set $edi = 1", "-ex", "continue", binary],
                               capture_output=True, env=env, text=True, timeout=4, check=True)
        assert "You live in prehistoric times\n\n" in probe.stdout, probe
        assert "exited normally" in probe.stdout, probe
