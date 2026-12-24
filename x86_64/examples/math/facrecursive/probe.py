"""Inject full-width operands into the first conversion of the DWARF build."""
import subprocess
import sys

for n in [2**64, 10**38, 2**128 - 1]:
    result = subprocess.run([
        "gdb", "-nx", "-q", "-batch", "-ex", "break Bits128ToDecimal",
        "-ex", "run 0", "-ex", "disable 1", "-ex", f"set $rax={hex(n % 2**64)}",
        "-ex", f"set $rdx={hex(n >> 64)}", "-ex", "continue", "--args", sys.argv[1]
    ], capture_output=True, timeout=8, check=True, text=True)
    assert f"{n}!=1\n" in result.stdout, result
print("Upper limbs and maximum unsigned 128-bit value passed")
