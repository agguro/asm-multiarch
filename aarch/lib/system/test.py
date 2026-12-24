"""Isolated file metadata and process-local mapping and timer tests."""
import errno
import os
from pathlib import Path
import resource
import struct
import subprocess
import sys
import tempfile
import time

qemu, root, binary = sys.argv[1:]
run = [qemu, "-L", root, binary]


def limit_fds():
    # Keep a leak from hiding behind a high descriptor limit.
    soft, hard = resource.getrlimit(resource.RLIMIT_NOFILE)
    resource.setrlimit(resource.RLIMIT_NOFILE, (min(64, soft), hard))


with tempfile.TemporaryDirectory() as tmp:
    folder = Path(tmp)
    file = folder / "file"
    file.touch()
    link = folder / "link"
    link.symlink_to(file)
    fifo = folder / "pipe"
    os.mkfifo(fifo)
    for path in (folder, file, link, fifo, folder / "missing"):
        out = subprocess.check_output(run + [path], timeout=4, preexec_fn=limit_fds)
        try:
            st = path.stat()
        except FileNotFoundError:
            expected = [-errno.ENOENT]*258
        else:
            low = (st.st_dev & 255) << 16 | (st.st_ino & 65535)
            expected = [((i & 255) << 24) | low for i in range(258)]
        assert list(struct.unpack("<258q", out)) == expected, path

start = time.monotonic()
out = subprocess.check_output(run, timeout=6)
assert time.monotonic() - start >= 1
words = struct.unpack("<132q", out)
assert words[:128] == (os.sysconf("SC_PAGE_SIZE"),)*128, words[:3]
assert words[128:] == (-errno.EINVAL, 0, 0, -errno.EINTR), words[128:]
print(binary, "1032 keys, ENOENT, 128 page probes at", words[0], "and four delays passed")
