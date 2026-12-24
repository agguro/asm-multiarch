"""Compare metadata on private fixtures; no IPC resource is created."""
import ctypes as c
import errno
import os
from pathlib import Path
import sys
import tempfile

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
ftok = module.ftok
ftok.argtypes = [c.c_char_p, c.c_uint64]
ftok.restype = c.c_int64
count = 0
with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    file = root / 'file'
    file.touch()
    (root / 'link').symlink_to(file)
    os.mkfifo(root / 'fifo')
    before = set(os.listdir('/proc/self/fd'))
    for path in [root, file, root / 'link', root / 'fifo']:
        meta = path.stat()
        ids = [65] if 'smoke' in sys.argv else [*range(256), 257, 2**64 - 1]
        for project in ids:
            expected = int.from_bytes(bytes([project & 255, meta.st_dev & 255]) +
                                      (meta.st_ino & 65535).to_bytes(2, 'big'), 'big')
            result = ftok(bytes(path), project)
            if result != expected:
                raise AssertionError((path, project, result, expected))
            count += 1
    if ftok(bytes(root / 'absent'), 65) != -errno.ENOENT:
        raise AssertionError('missing path')
    if set(os.listdir('/proc/self/fd')) != before:
        raise AssertionError('descriptor leak')
print('ftok', count, 'keys, ENOENT and descriptor check passed')
