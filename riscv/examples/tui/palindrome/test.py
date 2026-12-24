"""Case-sensitive comparisons are bytewise and include empty arguments."""
from pathlib import Path
import subprocess
import sys
import tempfile

exe = Path(sys.argv[1]).resolve()
archive = sys.argv[2] == 'archive'
with tempfile.TemporaryDirectory() as tmp:
    usage = (b'Palindrome by Agguro.\nusage: palindrome string1 string2 ...\n' if archive
             else b'Palindrome by agguro.\nusage: palindrome string1 ...\n')
    run = subprocess.run([sys.argv[3], "-L", sys.argv[4], exe], cwd=tmp, env={}, capture_output=True, check=True, timeout=2)
    if (run.stdout, run.stderr) != ((usage, b'') if archive else (b'', usage)):
        raise AssertionError('usage')
    cases = [b'', b'x', b'Aa', b'aa', b'abc', b'aba', b'abba', b'a b a', b'\xffa\xff',
             b'y' * 255 + b'X' + b'y' * 255, b'z' * 120 + b'a']
    run = subprocess.run([sys.argv[3], "-L", sys.argv[4], exe, *cases], cwd=tmp, env={}, capture_output=True, check=True, timeout=2)
    expected = b''.join(v + b' is ' + (b'' if v == v[::-1] else b'not ') +
                        b'a palindrome.\n' for v in cases)
    if run.stdout != expected or run.stderr:
        raise AssertionError('comparison')
    with exe.open('rb') as badfd:
        run = subprocess.run([sys.argv[3], "-L", sys.argv[4], exe, 'abc'], cwd=tmp, env={}, stdout=badfd, timeout=2)
        if run.returncode != 1:
            raise AssertionError('write failure')
print(sys.argv[2], '11 strings, usage and error passed')
