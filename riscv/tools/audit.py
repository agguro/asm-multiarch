"""Check maintained sources and optionally list reviewed make selections."""
from collections import defaultdict, Counter
import csv
from pathlib import Path
import re
import subprocess
import sys

root = Path(__file__).resolve().parents[1]


def rows(name):
    with (root / name).open(newline='') as stream:
        for row in csv.DictReader(stream, delimiter='\t'):
            if None in row or not all(row.values()):
                raise ValueError(row)
            yield row


ledger = defaultdict(set)
for row in rows('../PROGRESS.tsv'):
    if row['architecture'] == 'riscv':
        ledger[row['group']].add(row['lifecycle'])
        if row['lifecycle'] == 'COMPLETE':
            ref = row['reference']
            path = (root.parent / ref.removeprefix('add:')).resolve()
            if not ref.startswith('add:riscv/') or root not in path.parents or not path.is_file():
                raise ValueError(f'Invalid progress reference {ref}')
            if row['environment'] == 'QEMU_USER' and (
                    row['build'] != 'LINKED' or row['runtime'] != 'FUNCTIONAL_TESTED'):
                raise ValueError(row)
sources = list(rows('sources.tsv'))
references = defaultdict(set)
for row in rows('../x86_64/sources.tsv'):
    references[row['baseline_group']].update(row['destination'].split(';'))
groups = set(references)
destinations = set()
if len(sources) != len(groups) or {r['baseline_group'] for r in sources} != groups or ledger.keys() != groups:
    raise ValueError('baseline, source and progress groups must agree')
catalog = (root / 'CATALOG.md').read_text()
for link in re.findall(r'\]\(([^)#]+)', catalog):
    if ':' not in link and not (root / link).exists():
        raise ValueError(f'Missing catalog target {link}')
for row in sources:
    key = row['baseline_group']
    if set(row['x86_reference'].split(';')) != references[key]:
        raise ValueError(f'{key}: changed reference')
    if key == 'bluetooth/hci_inquiry_scan':
        if row['status'] != 'OWNER_IMPLEMENTATION_PENDING, NOT_RUN / OWNER_TEST_PENDING':
            raise ValueError('owner reservation changed')
    if ledger[key] != {row['status'].split(',')[0]}:
        raise ValueError(key)
    if row['status'] == 'COMPLETE':
        for name in row['destination'].split(';'):
            destinations.add(name)
            path = root / name
            if (root not in path.resolve().parents or name + '/README.md' not in catalog
                    or not all((path / x).is_file() for x in ('Makefile', 'README.md'))):
                raise ValueError(name)
tests = list(rows('tools/tests.tsv'))
if len(tests) != len(destinations) or {t['directory'] for t in tests} != destinations:
    raise ValueError('reviewed selections and completed destinations differ')
for test in tests:
    if 'hci_inquiry_scan' in test['directory'] or test['target'] not in ('test-all', 'test', 'check'):
        raise ValueError(test)
for path in root.rglob('*'):
    if path.relative_to(root).parts[0] not in ('examples', 'lib', 'non-pie', 'include', 'tests', 'common') or path == root / 'include/unistd.inc':
        continue
    if 'build' in path.parts or path.suffix not in ('.s', '.S', '.ld', '.inc', '.asm'):
        continue
    text = path.read_text()
    if (path.suffix in ('.S', '.asm') or 'Architecture: RISC-V 64' not in text
            or 'File:         ' + path.name not in text or '.intel_syntax' in text):
        raise ValueError(path)
    for i, line in enumerate(text.splitlines(), 1):
        if ('\t' in line or line.rstrip() != line or
                (line and not line.startswith(('    ', '#')) and not line.endswith(':'))):
            raise ValueError(f'{path}:{i}')
subprocess.run(['git', 'diff', '--quiet', '9ed3809f0', '--', 'nasm-archive', 'nasm-review'],
               cwd=root.parent, check=True)
if sys.argv[1:] == ['--list']:
    for test in tests:
        print(test['directory'], test['target'])
else:
    print(Counter(r['status'].split(',')[0] for r in sources))
