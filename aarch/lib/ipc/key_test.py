"""Check key bits without creating any IPC object."""
import ctypes
import errno
from pathlib import Path
import subprocess
import sys
import tempfile

lib = ctypes.CDLL(None)
binary = Path(sys.argv[3]).resolve()
with tempfile.TemporaryDirectory(dir=binary.parent) as tmp:
    path = Path(tmp, "fixture")
    for exists in (False, True):
        expected = -errno.ENOENT
        if exists:
            path.touch()
            expected = lib.ftok(bytes(path), 255) & 0xffffffff
        data = subprocess.check_output([sys.argv[1], "-L", sys.argv[2], binary, path],
                                       cwd=tmp, env={}, timeout=3)
        assert data == expected.to_bytes(8, "little", signed=True)
print("ftok high project byte and missing file passed")
