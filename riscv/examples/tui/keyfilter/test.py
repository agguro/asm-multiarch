"""Compare complete byte streams and exercise a private terminal."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import termios

binary = Path(sys.argv[1]).resolve()
archive = sys.argv[2] == "archive"
if archive:
    prompt = ("filter - by Agguro 2011 source:  FreeBSD Developers’ Handbook.\n"
              "The program shows the ASCII codes of the pressed keys. ESC terminates the "
              "program with key code or CTRL-C without.\nstart typing >> ").encode()
    marker = b"\x1b"
else:
    prompt = b"KeyFilter 2026 - Pure Assembly Edition\nType 'QUIT' to exit.\nstart typing >> "
    marker = b"QUIT"


def expected(data):
    before, found, _ = data.partition(marker)
    if found and not archive:
        before += b"QUI"
    codes = b"".join(b"%02X " % b for b in before)
    return prompt + codes + (b"1B" if found and archive else b"") + b"\n"


with tempfile.TemporaryDirectory() as work:
    os.chdir(work)
    for data in [b"", b"\x00\xff", bytes(range(28, 256)) + bytes(range(28)),
                 b"\x1b[A", b"quitQQUITmore", b"A" * 15 + marker + b"ignored",
                 b"B" * 64 + marker, b"\n\r\t"]:
        run = subprocess.run([sys.argv[3], "-L", sys.argv[4], binary], input=data, capture_output=True, timeout=3,
                             env={}, check=True)
        assert run.stdout == expected(data) and not run.stderr, data
    with open(os.devnull, "rb") as readonly:
        assert subprocess.run([sys.argv[3], "-L", sys.argv[4], binary], input=marker, stdout=readonly,
                              timeout=3, env={}).returncode == 1
    master, slave = os.openpty()
    try:
        saved = termios.tcgetattr(slave)
        with subprocess.Popen([sys.argv[3], "-L", sys.argv[4], binary], stdin=slave, stdout=subprocess.PIPE,
                              env={}) as child:
            try:
                assert child.stdout.read(len(prompt)) == prompt
                assert not termios.tcgetattr(slave)[3] & (termios.ICANON | termios.ECHO)
                # Wait for each code before sending the next byte to force separate reads.
                for byte in b"x" + marker[:-1]:
                    os.write(master, bytes([byte]))
                    assert child.stdout.read(3) == b"%02X " % byte
                os.write(master, marker[-1:])
                assert child.wait(timeout=3) == 0
                assert child.stdout.read() == (b"1B\n" if archive else b"\n")
                assert termios.tcgetattr(slave) == saved
            finally:
                if child.poll() is None:
                    child.kill()
    finally:
        os.close(slave)
        os.close(master)
print(binary, "all bytes, stop marker, failed output and PTY restoration passed")
