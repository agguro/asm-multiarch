"""A single-use loopback fixture. No external hosts or identifiers."""
from pathlib import Path
import socket
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
profile = len(sys.argv) > 2
prefix = []
if profile:
    prefix = ["valgrind", "--tool=callgrind", "--dump-instr=yes", "--collect-jumps=yes",
              "--callgrind-out-file=" + str(binary.parent / "callgrind.out")]
host = "127.0.0.1"
environment = {}
body = b""
expected = (b"GET /check/XX/0000000000/XX/0000000000 HTTP/1.1\r\n"
            b"Host: localhost\r\nAccept: application/json\r\n"
            b"Accept-Language: en-US,en;q=0.5\r\nConnection: close\r\n\r\n")


streaming = binary.name == "viesvatchecker"
if streaming:
    form = b"memberStateCode=XX&number=0000000000&action=check&check=Verify"
    expected = (b"POST /taxation_customs/vies/vatResponse.html HTTP/1.1\r\n"
                b"Host: localhost\r\nUser-Agent: asm-linux-fixture\r\n"
                b"Accept: application/json,text/html\r\nAccept-Language: en-US,en;q=0.5\r\n"
                b"Referer: http://localhost/taxation_customs/vies/vieshome.do\r\n"
                b"Connection: close\r\nContent-Type: application/x-www-form-urlencoded\r\n"
                b"Content-Length: " + str(len(form)).encode() + b"\r\n\r\n" + form)
cgi = binary.name == "vatchecker-cgi"
if cgi:
    body = b"countrycode=XX&number=0000000001"
    environment = {"REQUEST_METHOD": "POST", "CONTENT_LENGTH": str(len(body))}
    expected = expected.replace(b"0000000000", b"0000000001", 1)
    header = b"Content-Type: application/json\r\n\r\n"


def exchange(response, output, status=0, full=False):
    if streaming:
        output = b"Connected\n" + output + b"\nConnection closed\n"
    with socket.socket() as s, open("/dev/full", "wb") as sink:
        s.settimeout(4)
        s.bind((host, 0))
        s.listen(1)
        with subprocess.Popen([*prefix, binary, str(s.getsockname()[1])], cwd=tmp,
                              stdin=subprocess.PIPE, env=environment, stderr=subprocess.PIPE,
                              stdout=sink if full else subprocess.PIPE) as p:
            try:
                p.stdin.write(body)
                p.stdin.flush()
                client, addr = s.accept()
                with client:
                    assert addr[0] == host
                    client.settimeout(3)
                    request = bytearray()
                    while len(request) < len(expected):
                        part = client.recv(1024)
                        assert part
                        request.extend(part)
                    assert request == expected, request
                    client.sendall(response[:3])
                    client.sendall(response[3:])
                    client.shutdown(socket.SHUT_WR)
                    assert client.recv(1) == b""
                out, err = p.communicate(timeout=4)
                assert (p.returncode, out) == (status, output), (p.returncode, err, str(out)[:80])
                if not profile:
                    assert bool(err) == bool(status), err
            finally:
                if p.poll() is None:
                    p.kill()


with tempfile.TemporaryDirectory() as tmp:
    sample = b'HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\n{}'
    exchange(sample, header + b"{}" if cgi else sample)
    if not profile:
        if streaming:
            for n in (0, 999, 1000, 1001, 4097):
                data = (bytes(range(256)) * 17)[:n]
                exchange(data, data)
        elif cgi:
            for n in (0, 95, 183, 90000):
                exchange(b"X: " + b"a"*n + b"\r\n\r\n{}", header + b"{}")
            for malformed in (b"", b"abc", b"no header"):
                exchange(malformed, b"", 1)
            with socket.socket() as guard:
                guard.bind((host, 0))
                guard.listen(1)
                guard.setblocking(False)
                for data, env in [(body, {}), (body, dict(environment, REQUEST_METHOD="GET")),
                                  (body, dict(environment, CONTENT_LENGTH="bad")),
                                  (body, dict(environment, CONTENT_LENGTH="33")),
                                  (body[:-1], environment), (body[:-1]+b"x", environment),
                                  (body.replace(b"XX", b"ZZ"), environment)]:
                    p = subprocess.run([binary, str(guard.getsockname()[1])], env=env, input=data, cwd=tmp,
                                       capture_output=True, timeout=1)
                    assert p.returncode == 1 and not p.stdout and p.stderr, p
                import select
                assert not select.select([guard], [], [], 0)[0]
        else:
            for n in (0, 99, 100, 101, 1048576):
                data = (bytes(range(256)) * (n//256 + 1))[:n]
                exchange(data, data)
        if not streaming:
            exchange(b"x"*1048577, b"", 1)
            exchange(sample, None, 1, full=True)
        with socket.socket() as reserved:
            reserved.bind((host, 0))
            for args in ([], [""], ["abc"], ["1023"], ["65536"], ["000000"],
                         [str(reserved.getsockname()[1])]):
                p = subprocess.run([binary, *args], env=environment, input=body,
                                   cwd=tmp, capture_output=True, timeout=1)
                assert p.returncode == 1 and not p.stdout and p.stderr, p
print(binary, "local fixture passed", "Callgrind" if profile else "native")
