"""Compare the high word after every full-width state update."""
import struct
import subprocess
import sys
import tempfile

qemu, root, *programs = sys.argv[1:]
seeds = [1, 42, 2**32, 2**63, 2**64-1, 0]
with tempfile.TemporaryFile() as stream:
    for seed in seeds:
        stream.write(struct.pack("<QQ", seed, 1024))
    for binary in programs:
        stream.seek(0)
        data = subprocess.check_output([qemu, "-L", root, binary], stdin=stream, timeout=5)
        rows = list(struct.iter_unpack("<1025Q", data))
        assert len(rows) == len(seeds)
        for initial, (state, *values) in zip(seeds, rows):
            if initial:
                assert state == initial
            for value in values:
                state = (69069*state+362437) % 2**64
                assert value == state >> 32
        print(binary, "6144 high dwords passed")
