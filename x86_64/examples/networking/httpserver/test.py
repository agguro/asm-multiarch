"""Exercise both server lifetimes without exposing a public listener."""
import os
from pathlib import Path
import signal
import socket
import subprocess
import sys
import tempfile
import time

binary = Path(sys.argv[1]).resolve()
basic = binary.parent.name == "basics"
host = "127.0.0.1"
prefix = []
if len(sys.argv) > 2:
    prefix = ["valgrind", "--tool=callgrind", "--dump-instr=yes", "--collect-jumps=yes",
              "--callgrind-out-file=" + str(binary.parent / "callgrind.%p")]


def check_reply(client):
    client.settimeout(3)
    with client.makefile("rb") as stream:
        headers, body = stream.read().split(b"\r\n\r\n", 1)
    assert headers.startswith(b"HTTP/1.1 200 OK\r\n")
    assert headers.count(b"Set-Cookie:") == 4
    assert (headers.index(b"Set-Cookie:") < headers.index(b"Content-Length:")) == basic
    assert b"Content-Length: %d\r\n" % len(body) in headers
    assert body.endswith(b"</html>") and b'method="post"' in body
    assert (b'action="/?t=1"' if basic else b'action="/"') in body


def exercise(loop):
    with socket.socket() as reserve:
        reserve.bind((host, 0))
        port = reserve.getsockname()[1]
    args = [*prefix, binary, str(port)] + (["loop"] if loop else [])
    with subprocess.Popen(args, env={}, cwd=tmp, stdout=subprocess.PIPE,
                          stderr=subprocess.PIPE, start_new_session=True) as p:
        try:
            assert p.stdout.readline() == b"starting...\n"
            assert p.stdout.readline() == b"server is listening\n"
            request = b"POST / HTTP/1.0\r\nContent-Length: 3\r\n\r\nx=y"
            with socket.create_connection((host, port), timeout=2) as first:
                if loop:
                    # An idle first peer must not prevent the second from completing.
                    with socket.create_connection((host, port), timeout=2) as second:
                        second.sendall(b"GET / HTTP/1.0\n\n")
                        check_reply(second)
                first.sendall(request)
                check_reply(first)
            if loop:
                children = Path(f"/proc/{p.pid}/task/{p.pid}/children")
                for _ in range(40):
                    if not children.read_text().strip():
                        break
                    time.sleep(.025)
                assert not children.read_text().strip()
                p.terminate()
            out, err = p.communicate(timeout=4)
            assert p.returncode == (-signal.SIGTERM if loop else 0), err
            assert request in out
            if loop:
                assert b"GET / HTTP/1.0\n\n" in out
        finally:
            if p.poll() is None:
                os.killpg(p.pid, signal.SIGKILL)


with tempfile.TemporaryDirectory() as tmp:
    exercise(False)
    if not prefix:
        exercise(True)
        version = subprocess.check_output([binary, "-v"], timeout=1)
        assert version == subprocess.check_output([binary, "-version"], timeout=1)
        assert b"Agguro" in version and b"GNU General Public License, version 2" in version
        with socket.socket() as busy:
            busy.bind((host, 0))
            busy.listen()
            for args in ([], ["-vx"], ["80"], [str(busy.getsockname()[1])]):
                p = subprocess.run([binary, *args], cwd=tmp, capture_output=True, timeout=1)
                assert p.returncode == 1 and p.stderr, p
print(binary, "server checks passed", "Callgrind" if prefix else "native")
