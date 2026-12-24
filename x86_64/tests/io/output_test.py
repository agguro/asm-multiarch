"""Only anonymous pipes; verify exact spans, wraps, error and short writes."""
import ctypes as c
import errno
import fcntl
import os
from pathlib import Path
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
span, string, array = module.write_span, module.print_stringz, module.print_uint8array
for fn, extra in [(span, 1), (string, 0), (array, 2)]:
    fn.argtypes = [c.c_int, c.c_void_p] + [c.c_size_t] * extra
    fn.restype = c.c_ssize_t
count = 0


def check(fn, args, expected, result):
    global count
    read, write = os.pipe2(os.O_NONBLOCK)
    try:
        actual = fn(write, *args)
        if actual != result:
            raise AssertionError((fn.__name__, actual, result))
    finally:
        os.close(write)
    try:
        data = os.read(read, 4096)
        if data != expected:
            raise AssertionError((fn.__name__, data, expected))
    finally:
        os.close(read)
    count += 1


check(string, (b'abc\0ignore',), b'abc', 3)
check(string, (b'',), b'', 0)
check(span, (b'a\0b', 3), b'a\0b', 3)
check(array, (None, 0, 3), b'', 0)
data = bytes(range(256))
for n in ([10] if 'smoke' in sys.argv else [1, 2, 9, 10, 11, 127, 128, 129, 255, 256]):
    for wrap in (0, 1, 2, 3, 10, 16, 255, 256, 2**64 - 1):
        output = bytearray()
        for i, value in enumerate(data[:n], 1):
            output.extend(f'{value:2d} '.encode())
            if wrap and (i == n or i % wrap == 0):
                output.append(10)
        check(array, (data, n, wrap), output, 0)

if 'smoke' not in sys.argv:
    for fn, args in [(string, (b'abc',)), (span, (data, 1)), (array, (data, 2, 1))]:
        if fn(-1, *args) != -errno.EBADF:
            raise AssertionError(fn.__name__)
        count += 1
    read, write = os.pipe2(os.O_NONBLOCK)
    try:
        capacity = fcntl.fcntl(write, fcntl.F_GETPIPE_SZ)
        payload = data * (2 * capacity // len(data))
        # One partial write succeeds. A second must report EAGAIN, not success.
        if span(write, payload, len(payload)) != -errno.EAGAIN:
            raise AssertionError('short write')
        if os.read(read, capacity) != payload[:capacity]:
            raise AssertionError('partial bytes')
        count += 1
    finally:
        os.close(write)
        os.close(read)
print(sys.argv[1], count, 'passed')
