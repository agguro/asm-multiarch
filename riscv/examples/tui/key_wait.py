"""Exercise both keyboard waits without touching the invoking terminal."""
import os
from pathlib import Path
import select
import signal
import subprocess
import sys
import tempfile
import termios

binary = Path(sys.argv[1]).resolve()
archive = sys.argv[2] == "archive"
enter = binary.name == "waitforenterkeypress"
prompt = b"Press " + (b"ENTER" if enter else b"any key") + b" to exit..."
ending = b"\n" + (bytes(4) if archive and not enter else b"")


def terminal(interrupt):
    master, slave = os.openpty()
    try:
        initial = termios.tcgetattr(slave)
        initial[3] &= ~termios.ECHO
        initial[3] |= termios.ECHONL
        initial[6][termios.VMIN] = 4
        termios.tcsetattr(slave, termios.TCSANOW, initial)
        saved = termios.tcgetattr(slave)
        with subprocess.Popen([sys.argv[3], "-L", sys.argv[4], binary], stdin=slave, stdout=subprocess.PIPE,
                              env={}) as child:
            try:
                assert select.select([child.stdout], [], [], 1)[0]
                assert child.stdout.read(len(prompt)) == prompt
                active = termios.tcgetattr(slave)
                assert not active[3] & (termios.ICANON | termios.ECHO | termios.ECHONL)
                if interrupt:
                    child.send_signal(signal.SIGINT)
                else:
                    os.write(master, b"x")
                    if enter:
                        assert not select.select([child.stdout], [], [], 0.05)[0]
                        os.write(master, b"y\n")
                assert child.wait(timeout=3) == (130 if interrupt else 0)
                assert child.stdout.read() == (b"" if interrupt else ending)
                assert termios.tcgetattr(slave) == saved
                assert not select.select([master], [], [], 0)[0]
            finally:
                if child.poll() is None:
                    child.kill()
    finally:
        os.close(slave)
        os.close(master)


with tempfile.TemporaryDirectory() as work:
    os.chdir(work)
    terminal(False)
    terminal(True)
    for data in (b"", b"xyz", b"\x1b[A\n", b"12345\n", b"\0\n"):
        success = b"\n" in data if enter else bool(data)
        run = subprocess.run([sys.argv[3], "-L", sys.argv[4], binary], input=data, capture_output=True, env={}, timeout=3)
        assert run.returncode == int(not success)
        assert run.stdout == prompt + (ending if success else b"")
    # File offset distinguishes read sizes even when the visible output matches.
    with tempfile.TemporaryFile() as stream:
        stream.write(b"\nABCDZ")
        stream.seek(0)
        subprocess.run([sys.argv[3], "-L", sys.argv[4], binary], stdin=stream, capture_output=True, check=True,
                       env={}, timeout=3)
        assert stream.tell() == (5 if archive else 1)
    with open(os.devnull, "rb") as readonly:
        assert subprocess.run([sys.argv[3], "-L", sys.argv[4], binary], input=b"\n", stdout=readonly,
                              env={}, timeout=3).returncode == 1
print(binary, "PTY completion and SIGINT, pipe, EOF, width and failed output passed")
