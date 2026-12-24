"""Exercise the same guarded grids and fixture as the x86_64 tests."""
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile

qemu, sysroot, binary = sys.argv[1:]
fixture = json.loads(Path('../../../x86_64/tests/vectors/sudoku.json').read_text())
cases = []


def cells(rows):
    return list(map(int, ''.join(rows)))


solution = [(row*3 + row//3 + col) % 9 + 1 for row in range(9) for col in range(9)]
for pos in range(81):
    for value in (0, solution[pos//9*9+(pos+1)%9], 10, 0xffffffff):
        grid = solution.copy()
        grid[pos] = value
        cases.append((grid, value == 0, solution if not value else grid))

answer = cells(fixture['answer'])
cases.extend([(cells(fixture['puzzle']), True, answer), (answer, True, answer),
              ([0]*81, True, None)])
for grid in (cells(fixture['impossible']), [2]*9 + answer[9:],
             [1] + [0]*9 + [1] + [0]*70, [1] + [0]*71 + [1] + [0]*8, [0]*80 + [10]):
    cases.append((grid, False, grid))

with tempfile.TemporaryFile() as stream:
    for grid, _, _ in cases:
        stream.write(struct.pack('<83I', 123, *grid, 456))
    stream.seek(0)
    output = subprocess.check_output([qemu, '-L', sysroot, binary], stdin=stream, timeout=10)
for (grid, valid, expected), result in zip(cases, struct.iter_unpack('<84I', output), strict=True):
    data = list(result[2:-1])
    if result[:2] != (valid, 123) or result[-1] != 456:
        sys.exit(f'status or canary changed for {grid}')
    if expected is not None and data != expected:
        sys.exit(f'unexpected grid for {grid}')
    if valid:
        groups = [data[i:i+9] for i in range(0, 81, 9)] + [data[i::9] for i in range(9)]
        groups += [[data[i+j] for j in (0, 1, 2, 9, 10, 11, 18, 19, 20)]
                   for i in (0, 3, 6, 27, 30, 33, 54, 57, 60)]
        if any(sorted(group) != list(range(1, 10)) for group in groups):
            sys.exit('invalid solution')
print(len(cases), 'guarded cases passed')
