"""Reproduce the read-only source audit at the pre-migration commit.

Run from repository root. Never overwrite the evolving progress ledger.
"""
import csv
from pathlib import Path
import re
import subprocess
import sys

BASE = '9ed3809f077505ed0a6b5fd796960750ca2beb05'
ROOTS = ['nasm-archive', 'nasm-review', 'x86_64', 'x86_64_consolidated']


def git(*args):
    return subprocess.check_output(['git', *args])


def classify(path):
    if path.startswith('nasm-archive/cracks/'):
        return 'excluded: historical challenge'
    if '/support/Nasm-source/' in path:
        return 'excluded: vendored assembler'
    if '/support/QtCreator/' in path or '/support/Automake/templates/' in path:
        return 'excluded: scaffolding'
    if '/manuals/' in path and not path.endswith('.asm'):
        return 'reference: manuals'
    return 'review'


def hints(pattern, text):
    return ';'.join(sorted(set(re.findall(pattern, text, re.M | re.I)))) or '-'


def main():
    writer = csv.writer(sys.stdout, delimiter='\t', lineterminator='\n')
    writer.writerow(['path', 'blob', 'scope', 'includes', 'conditions', 'targets', 'options'])
    # Read each tracked blob, including non-text assets. Do not execute recipes.
    with subprocess.Popen(['git', 'cat-file', '--batch'], stdin=subprocess.PIPE,
                          stdout=subprocess.PIPE) as proc:
        for record in git('ls-tree', '-rz', BASE, '--', *ROOTS).split(b'\0'):
            if not record:
                continue
            meta, name = record.decode().split('\t', 1)
            oid = meta.split()[2]
            proc.stdin.write((oid + '\n').encode())
            proc.stdin.flush()
            size = int(proc.stdout.readline().split()[-1])
            data = proc.stdout.read(size)
            assert proc.stdout.read(1) == b'\n'
            scope = classify(name)
            text = data.decode('latin1') if scope == 'review' and b'\0' not in data else ''
            recipe = Path(name).name.lower() in ('makefile', 'cmakelists.txt') or name.endswith(('.mk', '.pro', '.am'))
            asm = name.endswith(('.asm', '.s', '.inc', '.class', '.mac', '.template'))
            writer.writerow([name, oid, scope,
                hints(r"""^\s*[%.]include\s+["']([^"'\r\n\t]+)""", text) if asm else '',
                hints(r'^\s*[%.](?:if\w*|elif\w*)\s+([a-z_0-9.]+)', text) if asm else '',
                hints(r'^([\w./%-]+)\s*:(?!=)', text) if recipe else '',
                hints(r'(?:^|\s)(-[a-zA-Z][\w=+.-]*|BUILD_MODE=\w+)', text) if recipe else '-'])
        proc.stdin.close()
        assert proc.wait() == 0


if __name__ == '__main__':
    main()
