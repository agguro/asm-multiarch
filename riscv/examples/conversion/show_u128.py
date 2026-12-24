"""Check the legacy register interface, fixed-width digits and sample display."""
from pathlib import Path
import random
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
prefix = [sys.argv[2], '-L', sys.argv[3]]
radix = binary.name.removeprefix("bits128to")
width, code = {"binary": (128, "b"), "decimal": (39, "d"),
               "hexadecimal": (32, "X"), "octal": (43, "o")}[radix]
rng = random.Random(128)
values = [0, (1 << 128) - 1, (1 << 64) - 1]
values.extend(1 << bit for bit in range(128))
values.extend(rng.getrandbits(128) for _ in range(256))
with tempfile.TemporaryFile() as stream:
    for value in values:
        stream.write(value.to_bytes(16, 'little'))
    stream.seek(0)
    actual = subprocess.check_output(prefix + [binary.with_name('probe')], stdin=stream, timeout=5)
    assert actual == b''.join(f"!{value:0{width}{code}}!".encode() for value in values)

sample = int("0123456789ABCDEF" * 2, 16)
source = f"{sample:0128b}" if code == "X" else f"0x{sample:032X}"
digits = format(sample, "0128b" if code == "b" else code)
suffix = "" if code == "X" else "..."
expected = f"conversion to {radix} of {source}{suffix}\n{digits}\n".encode()
with tempfile.TemporaryDirectory() as work:
    result = subprocess.run(prefix + [binary], env={}, cwd=work, capture_output=True, timeout=3, check=True)
    assert result.stdout == expected and not result.stderr, result
    with open(binary, "rb") as readonly:
        assert subprocess.run(prefix + [binary], env={}, cwd=work, stdout=readonly, timeout=3).returncode == 1
print(radix, len(values), 'guarded fields, hint and failed output passed')
