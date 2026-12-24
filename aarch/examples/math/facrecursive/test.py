"""Check both historical invocation names and the whole factorial range."""
from math import factorial
from pathlib import Path
import re
import subprocess
import sys

binary = Path(sys.argv[1])
command = [sys.argv[2], "-L", sys.argv[3], binary]
usage = (f"Recursive Factorial - by Agguro - 2013\nUsage: {binary.name} n\n"
         "n must be an integer in [0..20]\n")


def run(*args):
    result = subprocess.run([*command, *args], env={}, capture_output=True, check=True, timeout=2)
    assert not result.stderr
    return result.stdout.decode()


for arg in [*map(str, range(21)), "00", "09"]:
    n = int(arg)
    assert re.fullmatch(rf"{n}!={factorial(n)}\nExecution time: [0-9]+\.[0-9]{{9}} secs\n",
                        run(arg)), arg
for args in [(), ("1", "2"), ("",), ("21",), ("000",), ("-1",), ("1a",), (" 1",)]:
    assert run(*args) == usage, args
with open("/dev/full", "wb") as full:
    assert subprocess.run([*command, "20"], env={}, stdout=full, timeout=2).returncode == 1
print(binary, "0..20, leading zeros, usage and failed output passed")
