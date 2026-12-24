from pathlib import Path
import socket
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
prefix = []
if len(sys.argv) > 2:
    prefix = ["valgrind", "--tool=callgrind", "--dump-instr=yes", "--collect-jumps=yes",
              "--callgrind-out-file=" + str(binary.parent / "callgrind.out")]
commands = [b"CWD fixture", b"USER fixture", b"PASS synthetic", b"SYST", b"PASV",
            b"PWD", b"CWD fixture", b"PWD", b"QUIT"]
codes = [530, 331, 230, 215, 227, 257, 250, 257, 221]
with tempfile.TemporaryDirectory() as tmp, socket.socket() as s:
    s.bind(("127.0.0.1", 0))
    s.listen(1)
    s.settimeout(4)
    for greeting in [b"220 " + b"a"*250 + b"\r\n", b"incomplete", b"x"*256]:
        with subprocess.Popen([*prefix, binary, str(s.getsockname()[1])], env={}, cwd=tmp,
                              stdout=subprocess.PIPE, stderr=subprocess.PIPE) as p:
            try:
                client, _ = s.accept()
                with client, client.makefile("rb") as stream:
                    client.settimeout(3)
                    client.sendall(greeting)
                    output = b"Connected\n"
                    ok = greeting.endswith(b"\n")
                    if ok:
                        output += greeting
                        for command, code in zip(commands, codes):
                            assert stream.readline(257) == command + b"\r\n"
                            line = b"%d fixture\r\n" % code
                            client.sendall(line[:1])
                            client.sendall(line[1:])
                            output += line
                        output += b"Connection closed\n"
                    client.shutdown(socket.SHUT_WR)
                    assert stream.read() == b""
                out, err = p.communicate(timeout=3)
                assert p.returncode == int(not ok) and out == output, (p.returncode, out, err)
            finally:
                if p.poll() is None:
                    p.kill()
        if prefix:
            break
print(binary, "local FTP fixture passed")
