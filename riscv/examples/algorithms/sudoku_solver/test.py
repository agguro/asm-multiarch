"""Check the archived Sudoku display and returned write errors."""
import json
from pathlib import Path
import subprocess
import sys

fixture = json.loads(Path('../../../../x86_64/tests/vectors/sudoku.json').read_text())
puzzle, answer = fixture['puzzle'], fixture['answer']


def display(rows):
    rule = '-' * 37 + '\n'
    return ''.join(rule + '|' + ''.join(' ' + digit + ' |' for digit in row.replace('0', ' '))
                   + '\n' for row in rows) + rule + '\n'


expected = '*' * 32 + '\n        Sudoku Solver\n' + '*' * 32 + '\n\n'
expected += display(puzzle) + display(answer)
qemu, sysroot, binary = sys.argv[1:]
command = [qemu, '-L', sysroot, binary]
result = subprocess.run(command, timeout=5, capture_output=True, check=True)
if result.stdout != expected.encode() or result.stderr:
    sys.exit('unexpected display')
with open(binary, 'rb') as badfd:
    if subprocess.run(command, stdout=badfd, timeout=5).returncode != 2:
        sys.exit('expected write failure')
print(len(result.stdout), 'bytes matched and failed write reported')
