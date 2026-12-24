"""Read-only checkpoint consistency checks; never build or execute examples."""
import csv
from collections import Counter, defaultdict
from pathlib import Path
import subprocess
import sys

arch = Path(__file__).resolve().parents[1]
repo = arch.parent
baseline = '9ed3809f0'


def read(path):
    with path.open(newline='') as stream:
        for i, row in enumerate(csv.DictReader(stream, delimiter='\t'), 2):
            if None in row or not all(row.values()):
                sys.exit(f'{path}:{i}: incomplete row or extra tab')
            yield row


ledger = defaultdict(list)
for row in read(repo / 'PROGRESS.tsv'):
    if row['architecture'] == arch.name:
        ledger[row['group']].append(row)
sources = defaultdict(list)
for row in read(arch / 'sources.tsv'):
    sources[row['baseline_group']].append(row)
errors = []
if sources.keys() != ledger.keys():
    errors.append('unpaired groups: ' + str(sorted(sources.keys() ^ ledger.keys())))
totals = Counter()
for key, entries in ledger.items():
    if key.startswith('excluded/'):
        if any(e['runtime'] != 'NOT_APPLICABLE' for e in entries):
            errors.append(f'{key}: expected historical exclusion')
        totals['EXCLUDED'] += 1
        continue
    states = {e['lifecycle'] for e in entries}
    state = next(iter(states)) if len(states) == 1 else 'IN_PROGRESS'
    if key == 'bluetooth/hci_inquiry_scan':
        state = 'OWNER_IMPLEMENTATION_PENDING'
        reserved = [e for e in entries if e['lifecycle'] == state]
        if (states != {'COMPLETE', state} or len(reserved) != 1
                or reserved[0]['runtime'] != 'OWNER_TEST_PENDING'
                or reserved[0]['build'] != 'NOT_RUN'
                or reserved[0]['environment'] != 'NOT_RUN'):
            errors.append(f'{key}: expected historical decoder and owner reservation')
    totals[state] += 1
    if state == 'IN_PROGRESS':
        print('resume:', key)
    for e in entries:
        if e['runtime'] == 'HARDWARE_REQUIRED':
            print('hardware test skipped:', key, e['selection'], e['evidence_or_blocker'])
        elif e['build'] in ('DEPENDENCY_MISSING', 'FAILED') or e['runtime'] in (
                'FAILED', 'DEPENDENCY_MISSING'):
            print('blocker:', key, e['selection'], e['evidence_or_blocker'])
        if e['reference'].startswith(('add:', 'path:')):
            target = repo / e['reference'].split(':', 1)[1]
            if arch not in target.resolve().parents or not target.exists():
                errors.append(f'{key}: missing reference {target}')
    if state not in ('COMPLETE', 'OWNER_IMPLEMENTATION_PENDING'):
        continue
    for item in sources[key]:
        if not item['status'].startswith(state):
            errors.append(f'{key}: unresolved source {item["input"]}')
        for name in item['destination'].split(';'):
            path = arch / name
            if arch not in path.resolve().parents or not path.exists():
                errors.append(f'{key}: missing destination {name}')
            if path.is_dir() and not all((path / x).is_file() for x in ('Makefile', 'README.md')):
                errors.append(f'{key}: missing build or docs at {name}')

subprocess.run(['git', 'diff', '--exit-code', '--quiet', baseline, '--',
                'nasm-archive', 'nasm-review'], cwd=repo, check=True)
print(arch.name, dict(totals))
if errors:
    sys.exit('\n'.join(errors))
