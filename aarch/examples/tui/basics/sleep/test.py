"""Check both complete output and elapsed delay in an isolated directory."""
from pathlib import Path
import subprocess
import sys
import tempfile
import time

binary = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory() as tmp:
    start = time.monotonic()
    run = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=tmp, capture_output=True, timeout=8, check=True)
    elapsed = time.monotonic() - start
    if elapsed < 5 or run.stderr or run.stdout != (
            b'sleeping for 5 seconds...\nback up and running.\n'):
        raise AssertionError((elapsed, run.stdout, run.stderr))
    with open(binary, 'rb') as readonly:
        failed = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=tmp, stdout=readonly, stderr=subprocess.PIPE,
                                timeout=2)
        if failed.returncode != 1 or failed.stderr:
            raise AssertionError('write failure')
print('delay, exact output and write error passed', round(elapsed, 3))
