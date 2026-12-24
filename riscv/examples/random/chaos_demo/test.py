"""Invoke the PIE, archive consumer and shared demo in isolated processes."""
from pathlib import Path
import re
import subprocess
import sys
import tempfile

qemu, root, path = sys.argv[1:]
binary = Path(path).resolve()
directory = binary.parent
constant = directory.name.startswith("libchaos-")
seed = 0x1234567890abcdef
high = ((69069 * seed + 362437) % 2**64) >> 32
with tempfile.TemporaryDirectory() as cwd:
    for program in (binary, directory / "consumer", directory / "dynamic"):
        disabled = [qemu, "-cpu", "rv64,v=false", "-L", root, program]
        assert subprocess.run(disabled, cwd=cwd, env={}, timeout=4).returncode == 77
        for width in (128, 256):
            command = [qemu, "-cpu", f"rv64,v=true,vlen={width},vext_spec=v1.0", "-L", root, program]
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
