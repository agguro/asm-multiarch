"""Compare the alignment probe with the kernel's page-size information."""
import ctypes as c
import os
from pathlib import Path
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
probe = module.pagesize
probe.argtypes = []
probe.restype = c.c_int64
expected = os.sysconf('SC_PAGE_SIZE')
maps = Path('/proc/self/maps')
count = 1 if 'smoke' in sys.argv else 128
before = maps.read_text()
for _ in range(count):
    result = probe()
    if result != expected:
        raise AssertionError((expected, result))
after = maps.read_text()
if before != after:
    raise AssertionError('mapped spans changed')
print('pagesize', expected, count, 'passed; unchanged maps')
