"""Check explicitly named maintained sources, never rewrite or recurse."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]


def issues(path):
    if ROOT not in path.parents or path.suffix not in {'.s', '.inc', '.ld'}:
        yield 0, 'expected an architecture-local .s, .inc or .ld'
        return
    lines = path.read_text().splitlines()
    header = '\n'.join(lines[:40])
    if not re.match(r'^(?:#|/\*) ={50,}', header):
        yield 1, 'missing initial divider'
    for field in ('Project', 'File', 'Description', 'Architecture'):
        if not re.search(rf'{field}:', header):
            yield 1, 'missing ' + field
    if not re.search(r'File:\s+' + re.escape(path.name) + r'\b', header):
        yield 1, 'wrong header filename'
    for number, line in enumerate(lines, 1):
        if line.rstrip() != line or '\t' in line:
            yield number, 'trailing whitespace or tab'
        if path.suffix == '.ld':
            continue
        code = line.partition('#')[0].rstrip()
        if not code:
            continue
        if re.search(r'\.intel_syntax\b', code, re.I):
            yield number, 'Intel syntax'
        if re.match(r'^\s*[.\w]+:', code):
            if code.startswith(' '):
                yield number, 'label must begin at column one'
        elif not re.match(r'^    \S', code):
            yield number, 'expected four spaces'
        elif code.split()[0].lower() != code.split()[0]:
            yield number, 'uppercase instruction or directive'


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit('usage: style.py SOURCE ...')
    failures = 0
    for argument in sys.argv[1:]:
        for line, message in issues(Path(argument).resolve()):
            print(f'{argument}:{line}: {message}')
            failures += 1
    sys.exit(bool(failures))
