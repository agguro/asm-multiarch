"""Compare the target library with the x86_64 circular-elimination oracle."""
from collections import deque
import struct
import subprocess
import sys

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

qemu, sysroot, binary = sys.argv[1:]
data = b''.join(struct.pack('<Q', n) for n in cases)
actual = subprocess.check_output([qemu, '-L', sysroot, binary], input=data, timeout=5)
for (n, survivor), pair in zip(cases.items(), struct.iter_unpack('<QQ', actual), strict=True):
    if pair != (64 - n.bit_length(), survivor):
        sys.exit(f'input {n}, unexpected {pair}')
print(len(cases), 'counts and survivors passed')
for length in range(1, 8):
    result = subprocess.run([qemu, '-L', sysroot, binary], input=bytes(length),
                            capture_output=True, timeout=3)
    assert result.returncode == 1 and not result.stdout and not result.stderr
