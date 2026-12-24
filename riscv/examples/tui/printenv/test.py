"""Every launch replaces the environment, including error and help tests."""
from pathlib import Path
import subprocess
import sys
import tempfile

exe = Path(sys.argv[1]).resolve()
archive = sys.argv[2] == 'archive'
env = {b'AB': b'prefix', b'A': b'x=y', b'EMPTY': b'', b'-X': b'test', b'B': b'line\ntwo'}
count = 0


def run(args, environment=env):
    global count
    count += 1
    return subprocess.run([sys.argv[3], "-L", sys.argv[4], exe, *args], env=environment, cwd=tmp, capture_output=True, timeout=2)


def check(args, expected, code=0, environment=env):
    result = run(args, environment)
    if (result.returncode, result.stdout, result.stderr) != (code, expected, b''):
        raise AssertionError((args, result))


with tempfile.TemporaryDirectory() as tmp:
    # QEMU user 7.2 prepends inherited entries while constructing guest envp.
    pairs = [k + b'=' + v for k, v in reversed(env.items())]
    check([], b'', environment={})
    check([], b'\n'.join(pairs) + b'\n')
    check(['-0'], b'\0'.join(pairs) + b'\0')
    check(['--null', 'EMPTY', 'A', 'B'], b'\0x=y\0line\ntwo\0')
    check(['A', 'AB', 'A'], b'x=y\nprefix\nx=y\n')
    check(['--', '-X'], b'test\n')
    check(['NOT_SET', 'A'], b'x=y\n', 1)
    check(['A'], b'', 1, {b'AB': b'prefix'})
    check([''], b'', 1)
    check(['A=x'], b'', 1)
    for option in ('-', '--ver', '--helpful', '-0x'):
        result = run([option])
        if result.returncode != 2 or result.stdout or option.encode() not in result.stderr:
            raise AssertionError((option, result))
    for option, marker in [('--help', b'Usage: ./printenv'),
                           ('--version', b'printenv (NASM' if archive else b'printenv (GAS')]:
        result = run([option])
        if result.returncode or result.stderr or not result.stdout.startswith(marker):
            raise AssertionError(option)
    with exe.open('rb') as badfd:
        result = subprocess.run([sys.argv[3], "-L", sys.argv[4], exe], cwd=tmp, env=env, stdout=badfd, timeout=2)
        if result.returncode != 2:
            raise AssertionError('output error')
print(sys.argv[2], count + 1, 'synthetic cases passed')
