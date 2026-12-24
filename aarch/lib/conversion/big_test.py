"""Compare complete BCD limbs, low return word, canaries and unchanged source."""
import random
import struct
import subprocess
import sys
import tempfile

qemu, root, binary = sys.argv[1:]
rng = random.Random(155)
expected = bytearray()
count = 3
with tempfile.TemporaryFile() as records:
    for size in [*range(1, 66), 128, 257]:
        extent = 8*((size*155+1023)//1024)
        values = [0, 1, (1 << (size*8))-1] + [rng.getrandbits(size*8) for _ in range(24)]
        for value in values:
            src = value.to_bytes(size, "little")
            records.write(struct.pack("<Q", size) + src)
            packed = int(str(value), 16).to_bytes(extent, "little")
            expected.extend(packed[:8] + b"!"*9 + packed + b"!"*(327-extent) + src)
            count += 1
    records.seek(0)
    assert subprocess.check_output([qemu, "-L", root, binary], stdin=records,
                                   timeout=10) == expected
print(binary, count, "guarded multiword checks passed")
