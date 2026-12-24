"""Check every printed index and unsigned term until overflow."""
from pathlib import Path
import re
import subprocess
import sys

binary = Path(sys.argv[1])
command = [sys.argv[2], "-L", sys.argv[3], binary]
title = "Fibonaccinumbers" if binary.name == "fibonacci" else "Fibonacci numbers (iteration)"
result = subprocess.run(command, env={}, check=True, capture_output=True, timeout=3, text=True)
assert not result.stderr
expected = [title + " - by Agguro - 2013"]
n, current, following = 0, 0, 1
while current < 2**128:
    expected.append(f"{n} : {current}")
    current, following = following, current + following
    n += 1
expected.append(f"Number of calculations: {n}")
assert result.stdout.startswith("\n".join(expected) + "\nExecution time : ")
assert re.fullmatch(r"[0-9]+\.[0-9]{9}s\n", result.stdout.split("Execution time : ")[1])
with open("/dev/full", "wb") as full:
    assert subprocess.run(command, env={}, stdout=full, timeout=2).returncode == 1
print(binary, n, "terms, count, timing and failed write passed")
