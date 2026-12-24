"""Signal only the live subprocess whose report we have checked."""
import os
from pathlib import Path
import select
import signal
import subprocess
import sys
import time

binary = Path(sys.argv[1])
command = [sys.argv[2], "-L", sys.argv[3], binary]
if len(sys.argv) > 4:
    command = ["valgrind", "--tool=callgrind", "--dump-instr=yes", "--collect-jumps=yes",
               f"--callgrind-out-file={binary.parent}/callgrind.out", binary]
p = subprocess.Popen(command, env={}, stdout=subprocess.PIPE, start_new_session=True, bufsize=0)
try:
    expected = f"PID {p.pid}: Working hard...\n".encode()
    def report():
        assert select.select([p.stdout], [], [], 3)[0]
        assert p.stdout.readline() == expected
    report()
    p.send_signal(signal.SIGSTOP)
    limit = time.monotonic() + 1
    while time.monotonic() < limit:
        pid, status = os.waitpid(p.pid, os.WUNTRACED | os.WNOHANG)
        if pid:
            assert os.WIFSTOPPED(status) and os.WSTOPSIG(status) == signal.SIGSTOP
            break
        time.sleep(.005)
    else:
        raise AssertionError("no stop event")
    p.send_signal(signal.SIGCONT)
    report()
    p.send_signal(signal.SIGUSR1)
    assert p.communicate(timeout=3)[0] == b"Done by SIGUSR1!\n"
    assert p.returncode == 0
finally:
    if p.poll() is None:
        p.kill()
    p.wait()
with open("/dev/full", "wb") as stream:
    assert subprocess.run(command, env={}, stdout=stream, timeout=1).returncode == 1
print(binary, "PID, SIGSTOP, SIGCONT, SIGUSR1 and output failure passed")
