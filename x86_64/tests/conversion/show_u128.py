"""Check the legacy register interface, fixed-width digits and sample display."""
import ctypes
from pathlib import Path
import random
import subprocess
import sys
import tempfile

binary, library = (Path(arg).resolve() for arg in sys.argv[1:])
radix = binary.name.removeprefix("bits128to")
width, code = {"binary": (128, "b"), "decimal": (39, "d"),
               "hexadecimal": (32, "X"), "octal": (43, "o")}[radix]
probe = ctypes.CDLL(str(library)).probe_u128
probe.argtypes = [ctypes.c_void_p, ctypes.c_uint64, ctypes.c_uint64]
probe.restype = ctypes.c_int
rng = random.Random(128)
values = [0, (1 << 128) - 1, (1 << 64) - 1]
values.extend(1 << bit for bit in range(128))
values.extend(rng.getrandbits(128) for _ in range(256))
for value in values:
    buf = ctypes.create_string_buffer(b"!" * (width + 2), width + 2)
    assert probe(ctypes.byref(buf, 1), value & ((1 << 64) - 1), value >> 64) == 0
    assert buf.raw == f"!{value:0{width}{code}}!".encode(), value

sample = int("0123456789ABCDEF" * 2, 16)
source = f"{sample:0128b}" if code == "X" else f"0x{sample:032X}"
digits = format(sample, "0128b" if code == "b" else code)
suffix = "" if code == "X" else "..."
expected = f"conversion to {radix} of {source}{suffix}\n{digits}\n".encode()
with tempfile.TemporaryDirectory() as work:
    result = subprocess.run([binary], env={}, cwd=work, capture_output=True, timeout=1, check=True)
    assert result.stdout == expected and not result.stderr, result
    with open(binary, "rb") as readonly:
        assert subprocess.run([binary], env={}, cwd=work, stdout=readonly, timeout=1).returncode == 1
