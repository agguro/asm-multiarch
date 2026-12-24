"""Check wait status, signal restoration and ftok-style metadata."""
import ctypes as c
import os
import subprocess
import sys
import tempfile

assert subprocess.check_output([sys.argv[2]], timeout=2) == b"=4294967295\n"
key = c.CDLL(sys.argv[1]).ipc_key
key.argtypes = [c.c_char_p, c.c_uint]
key.restype = c.c_long
with tempfile.TemporaryDirectory() as folder:
    path = os.fsencode(folder)
    st = os.stat(path)
    for project in range(1, 256):
        expected = project << 24 | (st.st_dev & 255) << 16 | st.st_ino & 65535
        assert key(path, project) == expected
    assert key(path + b"/absent", 1) == -2
print(sys.argv[1], "signal return, child status, decimal line and 255 keys passed")
