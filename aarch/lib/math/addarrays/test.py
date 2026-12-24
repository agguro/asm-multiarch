"""Match the x86_64 aligned fixture and include every surrounding byte."""
import random
import struct
import subprocess
import sys
import tempfile

rng = random.Random(123)
expected = bytearray()
with tempfile.TemporaryFile() as f:
    for dest in range(3):
        for _ in range(100):
            record = bytearray([0xa5] * 256)
            record[0] = dest
            for offset in (32, 96, 160):
                struct.pack_into("<8f", record, offset, *(rng.uniform(-1e4, 1e4) for _ in range(8)))
            f.write(record)
            a, b = (struct.unpack_from("<8f", record, offset) for offset in (32, 96))
            struct.pack_into("<8f", record, 32+64*dest, *(x+y for x, y in zip(a, b)))
            expected.extend(record)
    f.seek(0)
    run = subprocess.run([sys.argv[1], "-L", *sys.argv[2:]], stdin=f, env={},
                         capture_output=True, check=True, timeout=4)
    assert run.stdout == expected and not run.stderr
print(sys.argv[3], "300 guarded additions with both aliases passed")
