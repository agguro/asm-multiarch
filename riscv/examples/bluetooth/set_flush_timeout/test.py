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
    if binary.parent.name != "fixture":
        sys.exit("fixture required")
    with tempfile.TemporaryDirectory() as tmp, socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET) as s:
        s.bind(tmp+"/controller.sock")
        s.settimeout(2)
        s.listen(1)
        with subprocess.Popen([sys.argv[2], "-L", sys.argv[3], binary], cwd=tmp, stdout=subprocess.PIPE, stderr=subprocess.PIPE) as p:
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

lookup = bytes.fromhex("5e 4d 3c 2b 1a 02 01 00")
handle = b"\x23\x01"
done = bytes.fromhex("04 0e 06 01 28 0c 00") + handle
for result in (done, done[:-1], done[:-3]+b"\x01"+handle, done[:-2]+b"\x12\x34", b""):
    with exchange(b"Fixture accepted flush timeout.\n" if result == done else None) as peer:
        assert peer.recv(64) == lookup
        peer.sendall(lookup + handle)
        assert peer.recv(64) == bytes.fromhex("01 28 0c 04 23 01 a0 0f")
        peer.sendall(bytes.fromhex("04 0e 03 01 00 00"))
        if result:
            peer.sendall(result)
with exchange(None) as peer:
    assert peer.recv(64) == lookup
    peer.sendall(lookup)
print("six timeout fixture cases passed")
