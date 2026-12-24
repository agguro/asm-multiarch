"""Check archived display, immutable clues, rejection, rollback and board edges."""
import ctypes as c
import json
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(sys.argv[1]).resolve()
fixture = json.loads(Path('../../../tests/vectors/sudoku.json').read_text())
puzzle, answer = fixture['puzzle'], fixture['answer']


def display(rows):
    rule = '-' * 37 + '\n'
    return ''.join(rule + '|' + ''.join(' ' + digit + ' |' for digit in row.replace('0', ' '))
                   + '\n' for row in rows) + rule + '\n'


expected = '*' * 32 + '\n        Sudoku Solver\n' + '*' * 32 + '\n\n'
expected += display(puzzle) + display(answer)
with tempfile.TemporaryDirectory() as tmp:
    program = root / 'sudoku_solver'
    result = subprocess.run([program], cwd=tmp, capture_output=True, check=True, timeout=3)
    if result.stdout != expected.encode() or result.stderr:
        raise AssertionError('archive display')
    with program.open('rb') as badfd:
        failed = subprocess.run([program], cwd=tmp, stdout=badfd, timeout=2)
        if failed.returncode != 2:
            raise AssertionError('write failure')

solve = c.CDLL(str(root / 'probe.so')).solve_sudoku
solve.argtypes = [c.c_void_p]
solve.restype = c.c_int


def check(rows, valid):
    cells = list(map(int, ''.join(rows)))
    grid = (c.c_uint32 * 83)(0xdeadbeef, *cells, 0xabcdef01)
    status = solve(c.byref(grid, 4))
    if status != valid or grid[0] != 0xdeadbeef or grid[-1] != 0xabcdef01:
        raise AssertionError((status, valid, rows))
    data = grid[1:-1]
    if not valid:
        if data != cells:
            raise AssertionError('rollback')
        return
    if any(n and n != data[i] for i, n in enumerate(cells)):
        raise AssertionError('clue overwritten')
    groups = [data[i:i+9] for i in range(0, 81, 9)] + [data[i::9] for i in range(9)]
    groups += [[data[i+j] for j in (0, 1, 2, 9, 10, 11, 18, 19, 20)]
               for i in (0, 3, 6, 27, 30, 33, 54, 57, 60)]
    if not all(sorted(group) == list(range(1, 10)) for group in groups):
        raise AssertionError('invalid solution')


for rows in (puzzle, answer, ['0'*9]*9):
    check(rows, 1)
for rows in (fixture['impossible'], ['2' * 9] + answer[1:],
             ['100000000', '010000000'] + ['0'*9]*7,
             ['100000000'] + ['0'*9]*7 + ['100000000']):
    check(rows, 0)
bad = (c.c_uint32 * 81)()
bad[80] = 10
if solve(bad) != 0 or bad[80] != 10:
    raise AssertionError('range check')
print('exact display, write error and eight board cases passed')
