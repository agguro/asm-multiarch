"""Invoke the PIE, archive consumer and shared demo in isolated processes."""
from pathlib import Path
import re
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
directory = binary.parent
if "sse4_1" not in Path("/proc/cpuinfo").read_text().split():
    sys.exit("SSE4.1 required for qwordbin2hexascii")
constant = directory.name.startswith("libchaos-")
seed = 0x1234567890abcdef
high = ((69069 * seed + 362437) % 2**64) >> 32
shared = directory / "chaos_demo.so"
child = """import ctypes, sys
lib = ctypes.CDLL(sys.argv[1])
class Digits(ctypes.Structure):
    _fields_ = [('hi', ctypes.c_uint64), ('lo', ctypes.c_uint64)]
fn = lib.qwordbin2hexascii
fn.argtypes = [ctypes.c_uint64]
fn.restype = Digits
for n in (0, 0x0123456789abcdef, 2**64-1, 0xabcdef0123456789):
    assert bytes(fn(n)) == f'{n:016X}'.encode()
sys.exit(lib.chaos_run())
"""
with tempfile.TemporaryDirectory() as cwd:
    for command in [[binary], [directory / "consumer"], [sys.executable, "-I", "-c", child, shared]]:
        result = subprocess.run(command, cwd=cwd, env={}, timeout=4, check=True,
                                capture_output=True, text=True)
        assert not result.stderr
        if constant:
            assert result.stdout == "DEADBEEFCAFEBABE\n" * 2
        else:
            assert re.fullmatch(rf"00000000[0-9A-F]{{8}}\n{high:016X}\n", result.stdout)
        with open("/dev/full", "wb") as full:
            assert subprocess.run(command, cwd=cwd, env={}, timeout=4, stdout=full).returncode == 1
print(directory.name, "PIE, archive, shared demo and displayed hexadecimal passed")
