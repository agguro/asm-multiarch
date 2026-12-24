"""Ephemeral loopback TLS peer. No system trust changes or external traffic."""
from pathlib import Path
import socket
import ssl
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
request = b"GET / HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n"
payload = b"HTTP/1.1 200 OK\r\nContent-Length: 4096\r\n\r\n" + bytes(range(256))*16


def certificate(name):
    subprocess.run(["openssl", "req", "-x509", "-newkey", "ec",
                    "-pkeyopt", "ec_paramgen_curve:prime256v1", "-nodes", "-days", "1",
                    "-subj", "/CN="+name, "-addext", "subjectAltName=DNS:"+name,
                    "-keyout", "key.pem", "-out", "fixture.pem"], cwd=root,
                   capture_output=True, timeout=4, check=True)
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.load_cert_chain(root/"fixture.pem", root/"key.pem")
    return ctx


def run(ctx, case):
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        s.settimeout(3)
        s.listen(1)
        with subprocess.Popen([sys.argv[2], "-L", sys.argv[3], binary, str(s.getsockname()[1])], cwd=root, env={},
                              stdout=subprocess.PIPE, stderr=subprocess.PIPE) as p:
            try:
                raw, _ = s.accept()
                with raw:
                    raw.settimeout(3)
                    try:
                        with ctx.wrap_socket(raw, server_side=True) as tls:
                            assert case not in ("name", "untrusted")
                            data = bytearray()
                            while len(data) < len(request):
                                part = tls.recv(1024)
                                assert part
                                data.extend(part)
                            assert data == request
                            if case != "existing":
                                tls.sendall(payload)
                            if case == "ok":
                                tls.unwrap().close()
                    except ssl.SSLError:
                        if case not in ("name", "untrusted"):
                            raise
                out, err = p.communicate(timeout=3)
                assert not out and p.returncode == int(case != "ok"), (case, p.returncode, err)
                assert bool(err) == (case != "ok")
            finally:
                if p.poll() is None:
                    p.kill()
    if case in ("ok", "existing"):
        assert dest.read_bytes() == payload
        assert dest.stat().st_mode & 0o777 == 0o600
    else:
        assert not dest.exists()


with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    dest = root/"response.txt"
    for args in ([], ["443"], ["65536"], ["4567"]):
        p = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary, *args], env={}, cwd=root, timeout=2, capture_output=True)
        assert p.returncode == 1 and p.stderr and not dest.exists()
    other = certificate("wrong.invalid")
    run(other, "name")
    other = certificate("localhost")
    ctx = certificate("localhost")
    run(other, "untrusted")
    run(ctx, "truncated")
    run(ctx, "ok")
    run(ctx, "existing")
print(binary, "TLS fixture passed")
