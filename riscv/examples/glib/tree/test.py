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
        rows = result.stdout.splitlines()
        assert rows[0] == "Looking up Fred => value Loud"
        assert rows[1] in ("Tree height: 3", "Tree height: 4")
        assert rows[2:4] == ["Tree nodes: 7", "Tree:"]
        entries = {"Fred": "Loud", "Mary": "Obnoxious", "Sue": "Drunk", "John": "Quiet",
                   "Shelley": "Civil", "Mark": "Strange", "Renato": "Mighty"}
        assert rows[4:] == [f"key: {k} => value: {entries[k]}" for k in sorted(entries)[:4]]
