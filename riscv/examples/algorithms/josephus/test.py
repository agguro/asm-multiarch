"""Find the relocated debugger label using QEMU's first _start block."""
import re
import subprocess
import sys

qemu, sysroot, binary, nm = sys.argv[1:]
symbols = {}
for line in subprocess.check_output([nm, binary], text=True).splitlines():
    fields = line.split()
    if fields and fields[-1] in ('_start', 'survivor_ready'):
        symbols[fields[-1]] = int(fields[0], 16)
run = subprocess.run([qemu, '-L', sysroot, '-d', 'in_asm,cpu', binary],
                     timeout=5, capture_output=True, check=True)
if run.stdout != b'This program must be viewed in a debugger.\n':
    sys.exit('unexpected stdout')
blocks = run.stderr.split(b'IN: _start\n')[1:]
entry = int(blocks[0].split(b':', 1)[0], 16)
target = entry + symbols['survivor_ready'] - symbols['_start']
values = []
for block in blocks:
    pc = re.search(rb'\n pc +([0-9a-f]+)', block)
    if pc and int(pc[1], 16) == target:
        values.append(int(re.search(rb'x10/a0 +([0-9a-f]+)', block)[1], 16))
if values != [5]:
    sys.exit(f'unexpected survivor register {values}')
print('prompt matched and a0 = 5 at survivor_ready')
