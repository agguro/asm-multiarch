"""Compare complete output with independently decoded Linux directory batches."""
import ctypes
import os
from pathlib import Path
import struct
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
archive = sys.argv[2] == "archive"
types = {0: "unknown", 1: "named pipe", 2: "character device", 4: "directory",
         6: "block device", 8: "regular file", 10: "symbolic link",
         12: "unix domain socket", 14: "entry without type"}
getdents = ctypes.CDLL(None, use_errno=True).getdents64
getdents.argtypes = [ctypes.c_int, ctypes.c_void_p, ctypes.c_size_t]
getdents.restype = ctypes.c_ssize_t


def reference():
    line = b"-" * 105 + b"\n"
    heading = (b"     inode        |   next entry     |  record length  |       filetype             |  filename  \n"
               if archive else
               b"  inode   |   next entry     | record length |        filetype          |  filename  \n")
    output = bytearray(line + heading + line)
    total = 0
    names = []
    buf = ctypes.create_string_buffer(32768)
    fd = os.open(".", os.O_DIRECTORY)
    try:
        while True:
            size = getdents(fd, buf, len(buf))
            if size < 0:
                raise OSError(ctypes.get_errno(), "getdents64")
            if not size:
                break
            total += size
            pos = 0
            while pos < size:
                ino, off, length, kind = struct.unpack_from("<QQHB", buf, pos)
                assert 20 <= length <= size - pos
                name = buf[pos + 19:pos + length].split(b"\0", 1)[0]
                names.append(name)
                label = types.get(kind, "unknown")
                if archive:
                    row = f" {ino:016X} | {off:016X} |      {length:04X}       |  {kind:02X}    {label:18}  |  "
                else:
                    row = f" {ino} | 0x{off:X} |      {length} | {label:18}| "
                output.extend(row.encode() + name + b"\n")
                pos += length
    finally:
        os.close(fd)
    assert sorted(names) == sorted(os.listdir(b".") + [b".", b".."])
    footer = (f"                        Total length |  {total:016X}\n" if archive
              else f"                  Total length |{total}\n")
    return output + line + footer.encode(), total


def check():
    expected, total = reference()
    result = subprocess.run([sys.argv[3], "-L", sys.argv[4], binary], env={}, capture_output=True, timeout=5, check=True)
    assert not result.stderr and result.stdout == expected, (result.stdout[:500], expected[:500])
    return total


with tempfile.TemporaryDirectory() as work:
    os.chdir(work)
    check()
    Path("directory").mkdir()
    os.symlink("missing", "dangling")
    os.mkfifo("fifo")
    Path("a" * 255).touch()
    Path(os.fsdecode(b"name | \xff\n")).touch()
    check()
    for i in range(240):
        Path(f"multiple batches {i}").touch()
    assert check() > 8192
    with open(os.devnull, "rb") as readonly:
        assert subprocess.run([sys.argv[3], "-L", sys.argv[4], binary], env={}, stdout=readonly, timeout=5).returncode == 1
print(binary, "empty, mixed, multiple batches and failed output passed")
