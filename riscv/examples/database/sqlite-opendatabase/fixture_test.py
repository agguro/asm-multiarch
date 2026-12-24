"""Check the direct SQLite ABI against a private DSO in an empty directory."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
command = [sys.argv[2], "-L", sys.argv[3], binary]
refs = ("More info can be found at: http://www.sqlite.org/c3ref/open.html and "
        "http://www.sqlite.org/c3ref/close.html\n")
opened = "The database 'test.sqlite' is successfully opened\n"
failed = "The database 'test.sqlite' could not be created\n"
with tempfile.TemporaryDirectory() as tmp:
    for mode, line, code, message in (
        ("", opened, 0, ""),
        ("O", failed, 526, "fixture error"),
        ("N", failed, 7, "allocation failed"),
        ("B", opened, 5, "fixture error"),
    ):
        env = {"FAULT": mode, "LD_LIBRARY_PATH": str(binary.parent)}
        p = subprocess.run(command, env=env, cwd=tmp, text=True, capture_output=True, timeout=3)
        diagnostic = f"The error returned is: {code} - {message}.\n" if code else ""
        assert (p.returncode, p.stdout, p.stderr) == (int(bool(code)), line+diagnostic+refs, mode), p
    env["FAULT"] = ""
    with open("/dev/full", "wb") as stream:
        p = subprocess.run(command, env=env, cwd=tmp, stdout=stream, stderr=subprocess.PIPE, timeout=3)
        assert p.returncode == 1 and not p.stderr, p
    assert not list(Path(tmp).iterdir())
print(binary, "SQLite fixture success, open, allocation, busy close and flush failures passed")
