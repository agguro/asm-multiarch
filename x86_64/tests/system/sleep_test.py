"""Call only the selected object, not libc's different sleep API."""
import ctypes as c
import errno
from pathlib import Path
import signal
import sys
import time

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
sleep = module.sleep
sleep.argtypes = [c.c_int64]
sleep.restype = c.c_int64
if sleep(0) != 0 or sleep(-1) != -errno.EINVAL:
    raise AssertionError('zero or invalid interval')
if 'smoke' not in sys.argv:
    previous = signal.signal(signal.SIGALRM, lambda *args: None)
    try:
        signal.setitimer(signal.ITIMER_REAL, 0.05)
        if sleep(2) != -errno.EINTR:
            raise AssertionError('interrupted sleep')
    finally:
        signal.setitimer(signal.ITIMER_REAL, 0)
        signal.signal(signal.SIGALRM, previous)
    start = time.monotonic()
    if sleep(1) != 0 or time.monotonic() - start < 1:
        raise AssertionError('short sleep')
print(sys.argv[1], 'sleep passed', 'smoke' if 'smoke' in sys.argv else '4 cases')
