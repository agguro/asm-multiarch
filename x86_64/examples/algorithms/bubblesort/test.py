"""Run only the selected ELF and its local test wrapper, with a deadline."""
import ctypes as c
import json
from pathlib import Path
import signal
import subprocess
import sys
import tempfile

signal.alarm(6)
root = Path(sys.argv[1]).resolve()
step = int(sys.argv[2])
vectors = json.loads(Path('../../../tests/vectors/bubblesort.json').read_text())
probe = c.CDLL(str(root / 'probe.so')).probe
probe.argtypes = [c.c_void_p, c.c_size_t, c.POINTER(c.c_uint64)]
probe.restype = c.c_int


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
        buf = c.create_string_buffer(8 * len(items) + 18)
        c.memset(buf, 0xa5, len(buf))
        array = (c.c_int64 * len(items)).from_buffer(buf, offset)
        array[:] = items
        counts = (c.c_uint64 * 2)()
        result = probe(c.addressof(array) if items else None, len(items), counts)
        assert not result and list(array) == sorted(items), name
        assert tuple(counts) == expected(items), name
        assert buf.raw[:offset] == b'\xa5' * offset
        assert buf.raw[offset + c.sizeof(array):] == b'\xa5' * (18 - offset)

data = vectors[sys.argv[3]]
label = ['no optimization', 'n-th pass finds the n-th largest elements',
         'no check after last swap'][step]
fields = lambda numbers: ''.join(f'{v:20d}\n' for v in numbers)
iterations, swaps = expected(data)
output = ('Bubblesort Algorithm - Agguro 2012\nOptimization step: ' + label +
          '\nThe UNSORTED array:\n-------------------\n' + fields(data) +
          '\nThe SORTED array:\n-----------------\n' + fields(sorted(data)) +
          f'\nNumber of iterations: {iterations:20d}\nNumber of swaps     : {swaps:20d}\n\n')
with tempfile.TemporaryDirectory() as work:
    actual = subprocess.check_output([root / 'bubblesort'], cwd=work, timeout=2)
    assert actual == output.encode(), actual
print(sys.argv[1], 'PASS: full stdout, 18 ABI/vector checks;', iterations, swaps)
