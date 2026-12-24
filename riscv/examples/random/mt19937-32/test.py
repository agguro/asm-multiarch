"""Check the historical masked algorithm, including its initial extra twist."""
from pathlib import Path
import re
import subprocess
import sys


def reference(seed):
    state = [seed]
    for i in range(1, 624):
        x = state[-1]
        state.append((1812433253 * (x ^ (x >> 30)) + i) & 0xffffffff)

    def twist():
        for i in range(624):
            y = (state[i] & 0x80000000) + (state[(i+1) % 624] & 0x7fffffff)
            mixed = state[(i+397) % 624] ^ (y >> 1)
            if y % 2:
                mixed ^= 2567483615
            state[i] = mixed & 0x7fffffff

    twist()
    while True:
        twist()
        for x in state:
            x ^= x >> 11
            x ^= (x << 7) & 2636928640
            x ^= (x << 15) & 4022730752
            x ^= x >> 18
            yield x & 0x7fffffff


def validate(data, fixed):
    lines = data.split(b"\n")
    assert len(lines) == 100005 and lines[:2] == [
        b"Implementation of the 32 bits Mersenne Twister.", b"by Agguro - 2013"]
    assert lines[-3] == lines[-1] == b""
    assert re.fullmatch(rb"Execution time to generate and store 1000000 integers: [0-9]+\.[0-9]{9}s",
                        lines[-2]), lines[-2]
    oracle = reference(5489)
    for i in range(2, 100002):
        row = lines[i]
        assert len(row) == 129
        if fixed:
            expected = ",".join(f"{next(oracle):12}" for _ in range(10)).encode()
            assert row == expected, (i, row, expected)
        else:
            fields = row.split(b",")
            assert len(fields) == 10
            for value in fields:
                n = int(value)
                assert 0 <= n < 2**31 and value == b"%12d" % n


if __name__ == "__main__":
    binary = Path(sys.argv[1])
    if binary.suffix == ".txt":
        validate(binary.read_bytes(), False)
    else:
        result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], check=True, capture_output=True, timeout=18)
        assert not result.stderr
        validate(result.stdout, binary.parent.name.endswith("-fixture"))
        with open("/dev/full", "wb") as full:
            assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], stdout=full, timeout=2).returncode == 1
    print(binary, "1,000,000 values and timing format passed")
