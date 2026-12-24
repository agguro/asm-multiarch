"""Compare a circular deque simulation and word-boundary closed forms."""
from collections import deque
import ctypes as c
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory() as temp:
    run = subprocess.run([root / 'josephus'], cwd=temp, capture_output=True,
                         check=True, timeout=2)
    if run.stdout != b'This program must be viewed in a debugger.\n' or run.stderr:
        raise AssertionError(run)
module = c.CDLL(str(root / 'probe.so'))
for fn in [module.rotateLeft, module.nlz_bisect]:
    fn.argtypes = [c.c_uint64]
    fn.restype = c.c_uint64
cases = {}
for size in range(513):
    circle = deque(range(1, size + 1))
    while len(circle) > 1:
        circle.rotate(-1)
        circle.popleft()
    cases[size] = circle[0] if circle else 0
for bit in range(9, 64):
    top = 1 << bit
    cases.update({top-1: top-1, top: 1, top+1: 3, 2*top-1: 2*top-1})
for size, expected in cases.items():
    if module.nlz_bisect(size) != 64 - size.bit_length():
        raise AssertionError(('leading zeros', size))
    if module.rotateLeft(size) != expected:
        raise AssertionError((size, expected, module.rotateLeft(size)))
print(len(cases), 'counts and survivors passed')
