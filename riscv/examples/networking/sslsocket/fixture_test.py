"""Offline file and transfer tests. No network or TLS operations."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary, qemu, root = sys.argv[1:]
run = [qemu, "-L", root, Path(binary).resolve()]
request = b"GET / HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n"
data = bytes(range(256))*16+b"end"
with tempfile.TemporaryDirectory() as tmp:
    path = Path(tmp)/"response.txt"
    for port in ("80", "65536", "4444", "3333", "2222", "1111", "1111"):
        existed = path.exists()
        p = subprocess.run(run+[port], cwd=tmp, env={}, input=data, timeout=3,
                           capture_output=True)
        error = port != "1111" or existed
        assert p.returncode == int(error) and bool(p.stderr) == error
        assert p.stdout == (request if port in ("1111", "2222", "3333") else b"")
        if port == "1111":
            assert path.read_bytes() == data and path.stat().st_mode & 0o777 == 0o600
        else:
            assert not path.exists()
print(binary, "seven offline cases passed, TLS not exercised")
