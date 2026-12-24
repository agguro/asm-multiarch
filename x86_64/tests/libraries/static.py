"""Observe the raw write result and output without redirecting the parent."""
import ctypes as c
import errno
import os
from pathlib import Path
import subprocess
import sys

expected = b"hello, you are in the static library\n"
library = Path(sys.argv[1]).resolve()
if len(sys.argv) == 3:
    write = c.CDLL(str(library)).writestring
    write.argtypes = []
    write.restype = c.c_long
    if sys.argv[2] == "closed":
        os.close(1)
        assert write() == -errno.EBADF
    else:
        assert write() == len(expected)
else:
    assert library.with_name("libstatic.a").resolve(strict=True) == library.with_suffix(".a")
    for mode in ("open", "closed"):
        run = subprocess.run([sys.executable, "-E", __file__, library, mode],
                             capture_output=True, timeout=1, check=True)
        assert run.stdout == (expected if mode == "open" else b"") and not run.stderr
