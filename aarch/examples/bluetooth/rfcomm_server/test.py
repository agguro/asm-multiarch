import select
from pathlib import Path
import socket
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
if binary.parent.name != "fixture":
    sys.exit("fixture required")
command = [sys.argv[2], "-L", sys.argv[3], binary]
with tempfile.TemporaryDirectory() as tmp:
    path = Path(tmp)/"peer.sock"
    path.write_bytes(b"occupied")
    assert subprocess.run(command, cwd=tmp, timeout=3).returncode == 1
    assert path.read_bytes() == b"occupied"
    path.unlink()
    for data in (b"", b"hello!", bytes(range(256))*4):
        with subprocess.Popen(command, cwd=tmp, stderr=subprocess.PIPE, stdout=subprocess.PIPE) as p:
            try:
                assert select.select([p.stderr], [], [], 3)[0]
                assert p.stderr.readline() == b"ready\n"
                with socket.socket(socket.AF_UNIX) as s:
                    s.settimeout(1)
                    s.connect(str(path))
                    s.sendall(data)
                out, err = p.communicate(timeout=3)
                assert p.returncode == 0 and not path.exists()
                assert out == (b"received ["+data+b"]\n" if data else b"")
                assert err == b"accepted connection from 02:1A:2B:3C:4D:5E\n"
            finally:
                if p.poll() is None:
                    p.kill()
print(binary, "server fixture passed")
