"""Supply only a newly allocated slave PTY and a disposable working directory."""
import os
from pathlib import Path
import pty
import select
import subprocess
import sys
import tempfile
import tty

binary = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory(dir=binary.parent) as tmp:
    fifo = Path(tmp, "xterm_fifo")
    master, slave = pty.openpty()
    try:
        tty.setraw(slave)
        def run(*args, stdin=slave, stdout=subprocess.PIPE):
            return subprocess.run([sys.argv[2], "-L", sys.argv[3], binary, *args], cwd=tmp, env={}, stdin=stdin,
                                  stdout=stdout, stderr=subprocess.PIPE, timeout=5)
        assert run().returncode == 1
        assert run("-x", "invalid").returncode == 1
        fifo.write_bytes(b"untouched")
        assert run("-p").returncode == 1 and fifo.read_bytes() == b"untouched"
        fifo.unlink()
        result = run("-p")
        assert (result.returncode, result.stdout, result.stderr) == (0, b"stdout: message received\n", b""), result
        assert select.select([master], [], [], 1)[0]
        assert os.read(master, 128) == b"stderr: message received\n"
        assert not fifo.exists()
        assert run("-p", stdin=subprocess.DEVNULL).returncode == 1
        assert not fifo.exists()
        with open("/dev/full", "wb") as stream:
            assert run("-p", stdout=stream).returncode == 1
        assert not list(Path(tmp).iterdir())
    finally:
        os.close(slave)
        os.close(master)
print(binary, "PTY redirection, bad input, FIFO collision, failed output and cleanup passed")
