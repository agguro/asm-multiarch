import os
import subprocess
import sys
sys.path.insert(0, "..")
from pipe_test import check


def report(reader):
    return (f"writing to file descriptor #{reader+1}\nreading from file descriptor #{reader}\n"
            'read "this is the test sentence"\n').encode()


check(report(3), b"pipe call error")
fds = []
try:
    while not fds or fds[-1] < 12:
        fds.append(os.open("/dev/null", os.O_RDONLY))
    assert subprocess.check_output([sys.argv[2], "-L", sys.argv[3], sys.argv[1]], env={}, pass_fds=fds, timeout=2) == report(fds[-1]+1)
finally:
    for fd in fds:
        os.close(fd)
print("multi-digit descriptor report passed")
