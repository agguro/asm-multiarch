"""Feed synthetic GPM records over a private Unix stream."""
from contextlib import contextmanager
import os
from pathlib import Path
import select
import socket
import struct
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
legacy = binary.parent.name == "legacy"
size, down, up = (26, 2, 4) if legacy else (28, 4, 8)


def record(kind, x=0, y=0, buttons=0, mods=0):
    return struct.pack("<BB6xhhI", buttons, mods, x, y, kind).ljust(size, b"\0")


@contextmanager
def session():
    with subprocess.Popen([sys.argv[2], "-L", sys.argv[3], binary], cwd=tmp, env={}, stdin=subprocess.PIPE,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE) as p:
        try:
            client, _ = server.accept()
            with client:
                client.settimeout(2)
                assert client.recv(16, socket.MSG_WAITALL) == struct.pack(
                    "<4Hii", 65535, 0, 0, 65535, p.pid, 0)
                yield p, client
        finally:
            if p.poll() is None:
                p.kill()


def finish(p, status=0):
    assert p.wait(timeout=2) == status
    assert not p.stderr.read()
    return p.stdout.read()


with tempfile.TemporaryDirectory() as tmp, socket.socket(socket.AF_UNIX) as server:
    p = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=tmp, capture_output=True, timeout=1)
    assert p.returncode == 1 and p.stderr == b"Cannot connect to mouse server\n"
    server.bind(tmp + "/gpm.sock")
    server.listen(1)
    server.settimeout(2)
    with session() as (p, client):
        client.sendall(b"x" * (size-1))
        client.shutdown(socket.SHUT_WR)
        finish(p, 1)
    with session() as (p, client):
        p.stdin.close()
        finish(p)
    with session() as (p, client):
        if binary.name == "gpm_mouse_client":
            first = record(4294967295, -32768, 32767)
            client.sendall(first[:13])
            p.stdin.write(b"z")
            p.stdin.flush()
            assert select.select([p.stdout], [], [], 1)[0]
            assert os.read(p.stdout.fileno(), 1) == b"z"
            client.sendall(first[13:] + record(0))
            client.shutdown(socket.SHUT_WR)
            assert finish(p) == (b"Event Type: 4294967295 at x=-32768 y=32767\n"
                                 b"Event Type: 0 at x=0 y=0\n")
        elif binary.name == "gpm_mouse_modifiers":
            client.sendall(record(up) + record(1))
            p.stdin.write(b"z")
            p.stdin.flush()
            for mods in range(16):
                for buttons in range(8):
                    client.sendall(record(down | 16, buttons=buttons, mods=mods))
                    expected = b"report string: "
                    for bit, label in ((1, b"Shift"), (4, b"Ctrl"), (8, b"Left Alt"), (2, b"Right Alt")):
                        if mods & bit:
                            expected += label + b" + "
                    for bit, label in ((4, b"Left"), (2, b"Middle"), (1, b"Right")):
                        if buttons & bit:
                            expected += b" " + label + b" Button click "
                    assert p.stdout.readline() == expected + b"\n"
            client.shutdown(socket.SHUT_WR)
            assert not finish(p)
        elif binary.name == "gpm_ncurses_menu":
            client.sendall(record(1, 34, 12)*2 + record(1, 35, 10))
            for y in range(10, 14):
                for x in (26, 27, 34, 35):
                    client.sendall(record(down, x, y))
            client.sendall(record(up, 27, 10) + record(down, 31, 14)
                           + record(1, 30, 14) + record(down, 30, 14))
            out = finish(p)
            assert out.startswith(b"\033[2J\033[H\033[?25l")
            assert out.endswith(b"\033[0m\033[2J\033[H\033[?25h")
            assert out.count(b"\033[7m") == 3
            for label in (b"Choice 1", b"Choice 3", b"Exit"):
                assert b"\033[7m"+label+b"\033[0m" in out
            assert out.count(b"Choice made") == 8
            for n in range(1, 5):
                line = b'\033[23;1HChoice made is : %d String Chosen is "Choice %d"\n' % (n, n)
                assert out.count(line) == 2
            assert out.count(b"\033[7;25H+" + b"-"*28 + b"+") == 3
        elif binary.name == "gpm_roi_windows":
            def cursor(row, col):
                return b"\033[%d;%dH" % (row, col)

            expected = bytearray(b"\033[2J\033[H\033[?25l")
            grid = [(1, 1), (12, 1), (1, 40), (12, 40)]
            for y, x in grid:
                for i in range(10):
                    expected += cursor(y+i, x)
                    expected += b"+"+36*b"-"+b"+" if i in (0, 9) else b"|"+36*b" "+b"|"
            for y, x in grid:
                client.sendall(record(1, x, y) + record(1, x+37, y+9))
                expected += cursor(y+1, x+1) + b"Entered".ljust(21)
                for buttons, label in ((7, b"Left"), (3, b"Middle"), (1, b"Right")):
                    client.sendall(record(down, x, y, buttons))
                    expected += cursor(y+8, x+1) + b"Mouse button down".ljust(21)
                    expected += cursor(y+5, x+1) + (label+b" Button clicked").ljust(21)
                client.sendall(record(up, x, y) + record(1, 39, y) + record(down, x, 11, 4))
                expected += cursor(y+8, x+1) + b"Mouse button up".ljust(21)
                expected += cursor(y+5, x+1) + b" "*21
                expected += cursor(y+1, x+1) + b"Leaving".ljust(21)
            assert p.stdout.read(len(expected)) == expected
            p.stdin.write(b"\x04")
            p.stdin.flush()
            assert finish(p) == b"\033[0m\033[2J\033[H\033[?25h"
        else:
            raise ValueError(binary)
print(binary, "Unix stream checks passed")
