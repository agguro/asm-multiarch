"""Check historical byte streams against a one-shot loopback listener."""
from pathlib import Path
import socket
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
profile = len(sys.argv) > 2
quiet = binary.parent.name == "quiet"
prefix = []
if profile:
    prefix = ["valgrind", "--tool=callgrind", "--dump-instr=yes", "--collect-jumps=yes",
              "--callgrind-out-file=" + str(binary.parent / "callgrind.out")]
host = "127.0.0.1"
chunk, expected = {
    "httpclient": (4096, b"GET /index.php HTTP/1.1\nUser-Agent: curl/7.68.0\nHost: localhost\n\n\n"),
    "sockettest": (1000, b"GET /hello.html HTTP/1.1\nUser-Agent: Mozilla/4.0 (compatible; MSIE5.01; Windows NT)\nHost: localhost\nAccept-Language: en-us\nConnection: Keep-Alive\n\n"),
    "httpsocket": (10240, b"GET /tests/fitnessmegashop/index.php HTTP/1.1\nHost: localhost\nUser-Agent: Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:34.0) Gecko/20100101 Firefox/34.0\n\n\n\n"),
    "socket": (100, b"GET / HTTP/1.1\nHost: localhost:4444\nUser-Agent: Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:34.0) Gecko/20100101 Firefox/34.0\nAccept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8\nAccept-Language: en-US,en;q=0.5\nCookie: dummycookie1=dummyvalue1;dummycookie2=dummyvalue2;\nConnection: keep-alive\npostvar1=postvalue1&postvar2=potvalue2&postvarn=postvaluen\n\n"),
}[binary.name]


def exchange(n):
    with socket.socket() as listener:
        listener.settimeout(4)
        listener.bind((host, 0))
        listener.listen(1)
        with subprocess.Popen([*prefix, binary, str(listener.getsockname()[1])], env={},
                              cwd=tmp, stdout=subprocess.PIPE, stderr=subprocess.PIPE) as p:
            try:
                client, addr = listener.accept()
                with client:
                    assert addr[0] == host
                    client.settimeout(3)
                    assert client.recv(len(expected), socket.MSG_WAITALL) == expected
                    if n is None:
                        assert client.recv(1) == b""  # SO_RCVTIMEO closes the connection.
                        out, err = p.communicate(timeout=2)
                        assert p.returncode == 1 and err and out == (b"" if quiet else b"Connected\n")
                        return
                    data = (bytes(range(256)) * (n//256 + 1))[:n]
                    client.sendall(data)
                    client.shutdown(socket.SHUT_WR)
                    out, err = p.communicate(timeout=4)
                    assert client.recv(1) == b""
                    assert p.returncode == 0, err
                    assert out == (data if quiet else b"Connected\n"+data+b"\nConnection closed\n")
            finally:
                if p.poll() is None:
                    p.kill()


with tempfile.TemporaryDirectory() as tmp:
    exchange(chunk+1)
    if not profile:
        for size in (0, chunk-1, chunk, 2*chunk+53):
            exchange(size)
        if binary.name == "httpclient":
            exchange(None)
        with socket.socket() as reserved:
            reserved.bind((host, 0))
            for args in ([], ["-1"], ["65536"], [str(reserved.getsockname()[1])]):
                p = subprocess.run([binary, *args], env={}, cwd=tmp, capture_output=True, timeout=1)
                assert p.returncode == 1 and not p.stdout and p.stderr, p
print(binary, "local stream passed", "Callgrind" if profile else "native")
