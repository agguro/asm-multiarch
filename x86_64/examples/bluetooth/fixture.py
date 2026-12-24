"""A disposable controller peer. Never access a Bluetooth adapter."""
from contextlib import contextmanager
from pathlib import Path
import socket
import subprocess
import sys
import tempfile


@contextmanager
def exchange(output):
    binary = Path(sys.argv[1]).resolve()
    with tempfile.TemporaryDirectory() as tmp, socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET) as s:
        s.bind(tmp+"/controller.sock")
        s.settimeout(2)
        s.listen(1)
        with subprocess.Popen([binary], cwd=tmp, stdout=subprocess.PIPE, stderr=subprocess.PIPE) as p:
            try:
                peer, _ = s.accept()
                with peer:
                    peer.settimeout(2)
                    yield peer
                out, err = p.communicate(timeout=2)
                assert p.returncode == int(output is None), (p.returncode, out, err)
                assert out == (output or b"")
                assert err == (b"controller fixture error\n" if output is None else b"")
            finally:
                if p.poll() is None:
                    p.kill()

if __name__ == "__main__":
    import runpy
    runpy.run_path("test.py", init_globals={"exchange": exchange})
