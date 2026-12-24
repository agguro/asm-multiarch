"""Check exact, short, empty and invalid reads into a guarded record."""
import ctypes as c
import os
import sys

for path in sys.argv[1:]:
    read = c.CDLL(path).read_exact
    read.argtypes = [c.c_int, c.c_void_p, c.c_size_t]
    read.restype = c.c_long
    buffer = c.create_string_buffer(258)
    out = c.byref(buffer, 1)
    for count in range(257):
        data = bytes(range(count))
        buffer.raw = b"!"*258
        fd, writer = os.pipe()
        try:
            assert os.write(writer, data) == count
        finally:
            os.close(writer)
        try:
            assert read(fd, out, 256) == int(count < 256)
            assert buffer.raw == b"!" + data + b"!"*(257-count)
            assert read(fd, out, 1) == 1
        finally:
            os.close(fd)
    assert read(-1, out, 0) == 0
    assert read(-1, out, 1) == -9
    print(path, "257 record sizes, guards, EOF and EBADF passed")
