"""Run only with the embedded fixtures and a disposable home."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory() as work:
    for _ in range(5):
        result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=work, timeout=3, check=True,
                                env=dict(HOME=work, LD_LIBRARY_PATH=str(binary.parent), LD_BIND_NOW="1", G_DEBUG="fatal-warnings"),
                                capture_output=True, text=True)
        assert not result.stderr, result.stderr
        pairs = {}
        pointers = set()
        for row in result.stdout.splitlines():
            address, pair = row.split(" : ")
            key, value = pair.split(" => ")
            assert address.startswith("0x") and int(address, 16) > 0
            assert key not in pairs and address not in pointers
            pairs[key] = value
            pointers.add(address)
        assert pairs == {"Fred": "Boring", "Mary": "Shifty", "Sue": "Nice",
                         "John": "Strange", "Shelley": "Abnormal",
                         "Markus": "Absent minded", "Renato": "Stubby toes"}
