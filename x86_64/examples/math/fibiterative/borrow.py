"""Cross a second boundary deterministically at the report breakpoint."""
import subprocess
import sys

result = subprocess.run([
    "gdb", "-nx", "-q", "-batch", "-ex", "break *report", "-ex", "run",
    "-ex", "set {long}&begin_time=11", "-ex", "set {long}((char*)&begin_time+8)=900000000",
    "-ex", "set {long}&end_time=13", "-ex", "set {long}((char*)&end_time+8)=42",
    "-ex", "continue", "--args", sys.argv[1]
], timeout=8, text=True, capture_output=True, check=True)
assert "Execution time : 1.100000042s\n" in result.stdout, result.stdout[-500:]
print("Nanosecond borrow passed")
