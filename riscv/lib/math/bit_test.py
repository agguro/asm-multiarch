"""Use bit strings to check sign and unselected bits independently."""
import random
import struct
import subprocess
import sys
import tempfile

qemu, root, binary = sys.argv[1:]
run = [qemu, "-L", root, binary]
rng = random.Random(746)
maximum = 2**64 - 1
cases = [(x, 64, n) for i in range(64) for x in (1 << i, maximum ^ (1 << i))
         for n in (0, 1, maximum)]
for width in [*range(67), maximum, 2**63]:
    for value in (0, maximum, 0xff64, 2**63, rng.getrandbits(64), rng.getrandbits(64)):
        for count in (0, 1, 2, 63, 64, 65, maximum, rng.getrandbits(64)):
            cases.append((value, width, count))


def rotate(x, width, count):
    if not 2 <= width <= 64:
        return x
    bits = f"{x:064b}"
    outer, body = bits[:65-width], bits[65-width:]
    shift = count % len(body)
    return int(outer + body[shift:] + body[:shift], 2)


with tempfile.TemporaryFile() as records:
    for case in cases:
        records.write(struct.pack("<QQQ", *case))
    records.seek(0)
    data = subprocess.check_output(run, stdin=records, timeout=6)
assert len(data) == 40*len(cases)
for (x, width, count), actual in zip(cases, struct.iter_unpack("<QQQQQ", data)):
    state = x ^ ((x << 13) & maximum)
    state ^= state >> 17
    state ^= (state << 5) & maximum
    expected = ((x if count else maximum ^ x).bit_count(), 64-x.bit_length(),
                rotate(x, width, count), rotate(x, width, -count), state)
    assert actual == expected, (x, width, count, actual, expected)
assert subprocess.run(run, input=b"x", timeout=3).returncode == 1
print(binary, len(cases), "population, leading zeros rotations and XOR shift records passed")
