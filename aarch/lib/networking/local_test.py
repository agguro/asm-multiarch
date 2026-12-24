"""Check port boundaries without connecting, then one temporary local peer."""
import socket
import subprocess
import sys

qemu, root, binary = sys.argv[1:]
run = [qemu, "-L", root, binary]
for port in ("", "80", "1023", "65536", "010240", "1x24", "-1234"):
    result = subprocess.check_output(run+[port], timeout=3, env={})
    assert result == (-22).to_bytes(8, "little", signed=True)+b"!"*18
for port in ("1024", "01025", "8080", "65535"):
    result = subprocess.check_output(run+[port], timeout=3, env={})
    expected = b"!\2\0"+int(port).to_bytes(2, "big")+b"\x7f\0\0\1"+bytes(8)+b"!"
    assert result == bytes(8)+expected
with socket.socket() as listener:
    listener.settimeout(3)
    listener.bind(("127.0.0.1", 0))
    listener.listen(1)
    subprocess.run(run+[str(listener.getsockname()[1]), "send"], check=True, timeout=3, env={})
    with listener.accept()[0] as peer:
        peer.settimeout(3)
        with peer.makefile("rb") as stream:
            assert stream.read() == bytes(range(256))*8
print(binary, "11 address guards, loopback 2048 bytes and EPIPE passed")
