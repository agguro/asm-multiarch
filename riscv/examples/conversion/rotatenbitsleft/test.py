"""Find the relocated debugger label using QEMU's first _start block."""
import struct
import tempfile
from pathlib import Path
import re
import subprocess
import sys

qemu, sysroot, binary, nm = sys.argv[1:]
symbols = {}
for line in subprocess.check_output([nm, binary], text=True).splitlines():
    fields = line.split()
    if fields and fields[-1] in ('_start', 'inspect_result'):
        symbols[fields[-1]] = int(fields[0], 16)
run = subprocess.run([qemu, '-L', sysroot, '-d', 'in_asm,cpu', binary],
                     timeout=5, capture_output=True, check=True)
if run.stdout != b'This program must be viewed in a debugger.\n':
    sys.exit('unexpected stdout')
blocks = run.stderr.split(b'IN: _start\n')[1:]
entry = int(blocks[0].split(b':', 1)[0], 16)
target = entry + symbols['inspect_result'] - symbols['_start']
values = []
for block in run.stderr.split(b'IN: _start\n')[1:]:
    pc = re.search(rb'\n pc +([0-9a-f]+)', block)
    if pc and int(pc[1], 16) == target:
        values.append(int(re.search(rb'x10/a0 +([0-9a-f]+)', block)[1], 16))
if values != [5]:
    sys.exit(f'unexpected rotation register {values}')
print('prompt matched and a0 = 5 at inspect_result')
with open(binary, 'rb') as badfd:
    if subprocess.run([qemu, '-L', sysroot, binary], stdout=badfd, timeout=3).returncode != 1:
        sys.exit('expected failed output')
values = set(range(257))
for bit in range(64):
    values.update([(1 << bit) - 1, 1 << bit, (1 << bit) + 1])
values.add((1 << 64) - 1)
values = sorted(values)
fmt = f'<{len(values)}Q'
with tempfile.TemporaryFile() as stream:
    stream.write(struct.pack(fmt, *values))
    stream.seek(0)
    actual = subprocess.check_output([qemu, '-L', sysroot, Path(binary).with_name('probe')],
                                     stdin=stream, timeout=5)
for n, result in zip(values, struct.unpack(fmt, actual), strict=True):
    bits = f"{n:b}"
    assert result == int(bits[1:] + bits[0], 2), n
    if 0 < n <= 256:
        circle = list(range(1, n + 1))
        while len(circle) > 1:
            circle.append(circle.pop(0))
            circle.pop(0)
        assert result == circle[0]
print(len(values), "distinct rotations")
