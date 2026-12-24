"""Compare the recursive program against a bounded iterative oracle."""
from pathlib import Path
import re
import subprocess
import sys

binary = Path(sys.argv[1])
command = [sys.argv[2], "-L", sys.argv[3], binary]
if binary.name == "fibrec":
    usage = ("Recursive Fibonacci - by Agguro - 2013\n"
             "Usage: fibrec n, where n must be an integer in [0..50]\n")
else:
    usage = ("Recursive Fibonacci (recursion) - by Agguro - 2013\n"
             "Usage: fibrecursive n,where n must be an integer in [0..50]\n")


def run(*args):
    result = subprocess.run([*command, *args], env={}, capture_output=True, check=True, timeout=2)
    assert not result.stderr
    return result.stdout.decode()


values = [0, 1]
for _ in range(29):
    values.append(sum(values[-2:]))
for arg in [*map(str, range(31)), "00", "09"]:
    n = int(arg)
    assert re.fullmatch(rf"fib\({n}\)={values[n]}     Execution time: [0-9]+\.[0-9]{{9}} secs\n",
                        run(arg)), arg
for args in [(), ("1", "2"), ("",), ("51",), ("000",), ("-1",), ("1a",), (" 1",)]:
    assert run(*args) == usage, args
with open("/dev/full", "wb") as full:
    assert subprocess.run([*command, "20"], env={}, stdout=full, timeout=2).returncode == 1
print(binary, "0..30, leading zeros, usage and failed output passed")
