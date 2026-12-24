"""Check RISC-V 64 call relocations before a GTK target library is available."""
from pathlib import Path
import subprocess
import sys

prefix, source, *libraries = sys.argv[1:]
obj = Path(source)
sections = (obj.parent / 'sections').read_text()
relocations = sections.split("Relocation section '.rela.text'", 1)[1].split("\n\n")[0]
if any(kind in relocations for kind in ('R_RISCV_64 ', 'R_RISCV_32 ', 'R_RISCV_RELAX')) or 'R_RISCV_CALL' not in relocations:
    sys.exit(f'{obj} unexpected text relocations')
if '<_start>:' not in (obj.parent / 'disassembly').read_text():
    sys.exit(f'{obj} missing process entry')
imports = {line.split()[-1] for line in subprocess.check_output(
    [prefix+'nm', '-u', obj], text=True).splitlines() if line.strip()}
if 'exit' not in imports or not {'gtk_init_check', 'gtk_application_new'} & imports:
    sys.exit(f'{obj} missing GTK initialization or exit')

# Optional name check only. Never link or load host libraries in the guest.
reference = Path('/usr/lib/x86_64-linux-gnu')
paths = [reference / lib for lib in libraries]
if all(path.is_file() for path in paths):
    symbols = subprocess.check_output(['nm', '-D', '--defined-only', *paths], text=True)
    names = {line.split()[-1].split('@')[0] for line in symbols.splitlines() if line.strip()}
    if imports - names:
        sys.exit(f'{obj} unresolved API names in host reference {sorted(imports-names)}')
    print(obj, len(imports), 'import names checked against host exports only')
else:
    print(obj, 'host reference unavailable, API name comparison skipped')
