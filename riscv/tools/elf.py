"""Static checks for direct-syscall RISC-V PIE programs."""
import os
import subprocess
import sys

prefix, loader, binary = sys.argv[1:]


def inspect(tool, *args):
    return subprocess.check_output([prefix + tool, *args, binary],
                                   env={**os.environ, 'LC_ALL': 'C'}, text=True)


headers = inspect('readelf', '-Whl')
dynamic = inspect('readelf', '-Wd')
symbols = inspect('readelf', '-Ws')
relocs = inspect('readelf', '-Wr')
code = inspect('objdump', '-d')
for label, value in [('Class', 'ELF64'), ('Machine', 'RISC-V'), ('Type', 'DYN')]:
    if not any(line.split(':', 1)[0].strip() == label and line.split(':')[1].strip().startswith(value)
               for line in headers.splitlines()):
        sys.exit(f'{binary}: expected {label} {value}')
entry = int(headers.split('Entry point address:')[1].split()[0], 16)
if ("double-float ABI" not in headers or not entry or f'[Requesting program interpreter: {loader}]' not in headers
        or not any('GNU_STACK' in line and ' RW ' in line for line in headers.splitlines())
        or 'RWE' in headers or 'PIE' not in dynamic or 'TEXTREL' in dynamic
        or 'NEEDED' in dynamic or 'R_RISCV_' in relocs
        or not any(line.endswith(' _start') and int(line.split()[1], 16) == entry
                   for line in symbols.splitlines()) or '<_start>:' not in code):
    sys.exit(f'{binary}: unexpected entry, segment, relocation or dependency')
