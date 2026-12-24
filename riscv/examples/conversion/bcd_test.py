"""Use the portable decimal vectors and check a0 before the debugger hint."""
from pathlib import Path
import random
import re
import struct
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
prefix = [sys.argv[2], '-L', sys.argv[3]]
reverse = binary.name == 'bcd2bin'
rng = random.Random(52)
values = list(range(10000))
for width in range(1, 17):
    values.extend([10 ** (width - 1), 10 ** width - 1])
    values.extend(rng.randrange(10 ** (width - 1), 10 ** width) for _ in range(100))
if not reverse:
    values.extend([10**16, 10**16+1, 2**63, 2**64-1])
packed = [int(str(v)[-16:], 16) for v in values]
inputs, expected = (packed, values) if reverse else (values, packed)
fmt = f'<{len(values)}Q'
with tempfile.TemporaryFile() as stream:
    stream.write(struct.pack(fmt, *inputs))
    stream.seek(0)
    actual = subprocess.check_output(prefix + [binary.with_name('probe')], stdin=stream, timeout=8)
    if struct.unpack(fmt, actual) != tuple(expected):
        sys.exit('conversion mismatch')
with binary.open('rb') as badfd:
    if subprocess.run(prefix + [binary], stdout=badfd, timeout=3).returncode != 1:
        sys.exit('expected write failure')
symbols = {}
for line in subprocess.check_output([sys.argv[4], binary], text=True).splitlines():
    fields = line.split()
    if fields and fields[-1] in ('_start', 'inspect_result'):
        symbols[fields[-1]] = int(fields[0], 16)
run = subprocess.run(prefix + ['-d', 'in_asm,cpu', binary], capture_output=True, timeout=5, check=True)
if run.stdout != b'This program must be viewed in a debugger.\n':
    sys.exit('unexpected stdout')
entry = int(run.stderr.split(b'IN: _start\n')[1].split(b':', 1)[0], 16)
target = entry + symbols['inspect_result'] - symbols['_start']
seen = []
for block in run.stderr.split(b'IN: _start\n')[1:]:
    pc = re.search(rb'\n pc +([0-9a-f]+)', block)
    if pc and int(pc[1], 16) == target:
        seen.append(int(re.search(rb'x10/a0 +([0-9a-f]+)', block)[1], 16))
if seen != [10**16-1 if reverse else 0x9999999999999999]:
    sys.exit(f'unexpected debugger result {seen}')
print(binary.name, len(values), 'conversions and debugger a0 passed')
