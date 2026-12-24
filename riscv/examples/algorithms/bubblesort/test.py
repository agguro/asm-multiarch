"""Reuse the x86_64 oracle and vectors with a target-side RISC-V psABI probe."""
import json
from pathlib import Path
import struct
import subprocess
import sys

root = Path(sys.argv[1]).resolve()
step = int(sys.argv[2])
vectors = json.loads(Path('../../../../x86_64/tests/vectors/bubblesort.json').read_text())


def run(name, packet=b''):
    return subprocess.check_output([sys.argv[4], '-L', sys.argv[5], root / name],
                                   input=packet, timeout=3)


def expected(items):
    values = items.copy()
    end = len(values)
    comparisons = 0
    swaps = sum(a > b for i, a in enumerate(items) for b in items[i+1:])
    while end > 1:
        last = 0
        comparisons += end - 1
        for i in range(1, end):
            if values[i-1] > values[i]:
                values[i-1], values[i] = values[i], values[i-1]
                last = i
        if not last:
            break
        end = [end, end - 1, last][step]
    return comparisons, swaps


for name, items in vectors.items():
    for offset in (8, 9):
        buf = bytearray([0xa5]) * 272
        fmt = f'<{len(items)}q'
        struct.pack_into(fmt, buf, offset, *items)
        actual = run('probe', struct.pack('<QQ', len(items), offset) + buf)
        struct.pack_into(fmt, buf, offset, *sorted(items))
        if actual != struct.pack('<QQ', *expected(items)) + buf:
            sys.exit(f'{name} at {offset}: unexpected counters, array or canaries')

data = vectors[sys.argv[3]]
label = ['no optimization', 'n-th pass finds the n-th largest elements',
         'no check after last swap'][step]
fields = lambda numbers: ''.join(f'{v:20d}\n' for v in numbers)
iterations, swaps = expected(data)
output = ('Bubblesort Algorithm - Agguro 2012\nOptimization step: ' + label +
          '\nThe UNSORTED array:\n-------------------\n' + fields(data) +
          '\nThe SORTED array:\n-----------------\n' + fields(sorted(data)) +
          f'\nNumber of iterations: {iterations:20d}\nNumber of swaps     : {swaps:20d}\n\n')
if run('bubblesort') != output.encode():
    sys.exit('unexpected stdout')
print(root.name, sys.argv[3], 'PASS full stdout, 18 ABI/vector checks', iterations, swaps)
