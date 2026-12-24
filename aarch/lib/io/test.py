"""Use an independent nonblocking pipe for each controlled output case."""
import fcntl
import os
import subprocess
import sys
import struct

qemu, sysroot, binary = sys.argv[1:]
for args, expected in [([], b'abc' + bytes([97, 0, 98])), (['partial'], b'Z' * 4096)]:
    read, write = os.pipe2(os.O_NONBLOCK)
    try:
        if fcntl.fcntl(write, fcntl.F_SETPIPE_SZ, 4096) != 4096:
            sys.exit('test needs a 4096-byte pipe')
        subprocess.run([qemu, '-L', sysroot, binary, *args], stdout=write,
                       timeout=3, check=True)
        if os.read(read, 4096) != expected:
            sys.exit('unexpected bytes in pipe')
    finally:
        os.close(write)
        os.close(read)

for payload in (b"", b"a\0b", bytes(range(256))*32):
    result = subprocess.run([qemu, "-L", sysroot, binary, "input", "record"],
                            input=payload, pipesize=4096, capture_output=True,
                            timeout=3, check=True, env={})
    assert result.stdout == payload and not result.stderr
print("read_exact empty, truncated, multi-read, zero length and EBADF passed")

for n in (1, 2, 9, 10, 11, 127, 128, 129, 255, 256):
    for wrap in (0, 1, 2, 3, 10, 16, 255, 256, 2**64-1):
        payload = struct.pack("<QQ", n, wrap) + bytes(range(256))
        result = subprocess.run([qemu, "-L", sysroot, binary, "byte", "array", "test"],
                                input=payload, capture_output=True, timeout=3, check=True)
        expected = bytearray()
        for i in range(n):
            expected.extend(f"{i:2} ".encode())
            if wrap and (i+1 == n or (i+1) % wrap == 0):
                expected.append(10)
        assert not result.stderr and result.stdout == expected, (n, wrap)
print("90 byte arrays, empty span and EBADF passed")
