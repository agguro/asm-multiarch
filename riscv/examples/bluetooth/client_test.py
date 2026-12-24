"""Check packed endpoints on stdout and payloads on a private Unix socket."""
from pathlib import Path
import socket
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
if binary.parent.name != "fixture":
    sys.exit("fixture required")
l2 = binary.name == "l2cap-client"
kind = socket.SOCK_SEQPACKET if l2 else socket.SOCK_STREAM
address = "02:1a:2B:3c:4D:5e"
args = [address] if l2 else []
with tempfile.TemporaryDirectory() as tmp, socket.socket(socket.AF_UNIX, kind) as s:
    def run(*values):
        return subprocess.run([sys.argv[2], "-L", sys.argv[3], binary, *values], cwd=tmp, env={}, capture_output=True, timeout=3)

    assert run(*args).returncode == 1
    s.bind(tmp + "/peer.sock")
    s.listen(1)
    s.settimeout(1)
    p = run(*args)
    assert (p.returncode, p.stderr) == (0, b""), p
    raw = bytes.fromhex(address.replace(":", ""))[::-1]
    expected = b"\x1f\0\x01\x10" + raw + bytes(4) if l2 else b"\x1f\0" + raw + b"\x01\0"
    assert p.stdout == expected, p
    peer, _ = s.accept()
    with peer:
        peer.settimeout(1)
        assert peer.recv(64) == b"hello!"
        assert peer.recv(1) == b""
    if l2:
        assert run().returncode == run(address, "extra").returncode == 2
        for bad in [address[:i] for i in range(len(address))] + [
                address+"0", address.replace(":", "-"), "gg"+address[2:], address[:-1]+"G"]:
            assert run(bad).returncode == 1, bad
print(binary, "endpoint and greeting passed")
