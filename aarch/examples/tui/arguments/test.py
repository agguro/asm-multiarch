"""Give the process a synthetic argv and no inherited environment."""
from pathlib import Path
import subprocess
import sys
import tempfile

exe = Path(sys.argv[1]).resolve()
archive = sys.argv[2] == 'archive'
command = [sys.argv[3], "-L", sys.argv[4], "-0", "sample", exe]
with tempfile.TemporaryDirectory() as tmp:
    for args in ([], [b''], [b'a b', b'', b'xyz'], [b'\xff', b'x\ny'],
                 [b'z'] * 11, [b'abc'] * 101):
        run = subprocess.run([*command, *args], cwd=tmp, env={},
                             capture_output=True, check=True, timeout=2)
        count = len(args) + (not archive)
        expected = b'argc        : %d\nProgramname : sample\nargv[]      : ' % count
        expected += b' '.join(args) + (b' ' if args and not archive else b'') + b'\n'
        if run.stdout != expected or run.stderr:
            raise AssertionError((expected, run.stdout, run.stderr))
    with exe.open('rb') as badfd:
        run = subprocess.run(command, cwd=tmp, env={}, stdout=badfd, timeout=2)
        if run.returncode != 1:
            raise AssertionError('write failure')
print(exe.name, sys.argv[2], '7 cases passed')
