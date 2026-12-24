"""Exact stdout, stderr, status and an unwritable descriptor."""
from pathlib import Path
import subprocess
import sys
import tempfile

exe = Path(sys.argv[1]).resolve()
expected = sys.argv[2].encode() + b'\n'
with tempfile.TemporaryDirectory() as tmp:
    run = subprocess.run([exe], cwd=tmp, capture_output=True, env={}, timeout=2, check=True)
    if run.stdout != expected or run.stderr:
        raise AssertionError((expected, run.stdout, run.stderr))
    with exe.open('rb') as badfd:
        failed = subprocess.run([exe], cwd=tmp, env={}, stdout=badfd,
                                stderr=subprocess.PIPE, timeout=2)
        if failed.returncode != 1 or failed.stderr:
            raise AssertionError(('write failure', failed.returncode, failed.stderr))
print(exe.name, 'exact greeting and output error passed')
