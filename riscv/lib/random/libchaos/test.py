"""Verify the dummy provider at both widths after ignored seed changes."""
import struct
import subprocess
import sys
import tempfile

qemu, root, *programs = sys.argv[1:]
with tempfile.TemporaryFile() as stream:
    for seed in (0, 42, 2**64-1):
        stream.write(struct.pack("<QQ", seed, 64))
    for binary in programs:
        stream.seek(0)
        data = subprocess.check_output([qemu, "-L", root, binary], stdin=stream, timeout=5)
        rows = list(struct.iter_unpack("<65Q", data))
        assert len(rows) == 3
        for row in rows:
            assert row[1:] == (0xcafebabe, 0xdeadbeefcafebabe)*32
        print(binary, "192 constant returns passed")
