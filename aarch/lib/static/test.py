"""Compare the archive and DSO entry points in separate emulated processes."""
import errno
from pathlib import Path
import subprocess
import sys

qemu, sysroot, directory = sys.argv[1:]
root = Path(directory).resolve()
assert (root / "libstatic.a").samefile(root / "static.a")
message = b"hello, you are in the static library\n"
for name in ("probe", "shared_probe"):
    for args, expected, code in [([], message, len(message)), (["close"], b"", -errno.EBADF)]:
        result = subprocess.run([qemu, "-L", sysroot, "-E", f"LD_LIBRARY_PATH={root}",
                                 root/name, *args], env={}, capture_output=True, check=True, timeout=3)
        assert result.stdout == expected and result.stderr == code.to_bytes(8, "little", signed=True)
print("archive alias, both greetings, lengths and EBADF passed")
