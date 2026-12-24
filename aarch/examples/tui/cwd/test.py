"""Compare kernel path bytes with synthetic absolute directories."""
from pathlib import Path
import subprocess
import sys
import tempfile

exe = Path(sys.argv[1]).resolve()
suffix = b'\0\n' if sys.argv[2] == 'archive' else b'\n'
with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp).resolve()
    for path in (root, root / 'a b', root / ('x' * 180), root / 'line\nbreak'):
        path.mkdir(exist_ok=True)
        run = subprocess.run([sys.argv[3], "-L", sys.argv[4], exe], cwd=path, capture_output=True, env={}, timeout=2, check=True)
        if run.stdout != bytes(path) + suffix or run.stderr:
            raise AssertionError((path, run.stdout, run.stderr))
    with exe.open('rb') as badfd:
        failed = subprocess.run([sys.argv[3], "-L", sys.argv[4], exe], cwd=root, env={}, stdout=badfd, timeout=2)
        if failed.returncode != 1:
            raise AssertionError('write failure')
print('cwd', sys.argv[2], '5 passed')
