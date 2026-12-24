"""Compare both historical 64-bit layouts and their different twist schedules."""
from pathlib import Path
import re
import subprocess
import sys

MASK = 2**64 - 1


def initialize(key):
    state = [19650218 if key else 5489]
    for i in range(1, 312):
        prev = state[-1]
        state.append((6364136223846793005 * (prev ^ (prev >> 62)) + i) & MASK)
    if key:
        i = 1
        for factor, count in [(3935559000370003845, 312), (2862933555777941757, 311)]:
            for j in range(count):
                prev = state[i-1]
                extra = key[j % len(key)] + j % len(key) if count == 312 else -i
                state[i] = ((state[i] ^ ((prev ^ (prev >> 62)) * factor)) + extra) & MASK
                i += 1
                if i == 312:
                    state[0] = state[-1]
                    i = 1
        state[0] = 1 << 63
    return state


def reference(mode):
    state = initialize([0x12345, 0x23456, 0x34567, 0x45678] if mode == "array" else [])
    skip = mode == "fixture"
    while True:
        for i in range(312):
            y = (state[i] & 0xffffffff80000000) | (state[(i+1) % 312] & 0x7fffffff)
            state[i] = state[(i+156) % 312] ^ (y >> 1) ^ ((y & 1) * 0xb5026f5aa96619e9)
        if skip:
            skip = False
            continue
        for y in state:
            y ^= (y >> 29) & 0x5555555555555555
            y ^= (y << 17) & 0x71d67fffeda60000
            y ^= (y << 37) & 0xfff7eee000000000
            yield y ^ (y >> 43)


binary = Path(sys.argv[1])
mode = binary.parent.name
result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], check=True, capture_output=True, timeout=18)
assert not result.stderr
lines = result.stdout.split(b"\n")
oracle = reference(mode)
if mode in ("array", "fallback"):
    assert lines[0] == b"1000 outputs of genrand64_int64()"
    assert len(lines) == 203 and lines[-2:] == [b"", b""]
    for row in lines[1:-2]:
        expected = "".join(f"{next(oracle):20} " for _ in range(5)).encode()
        assert row == expected, (row, expected)
else:
    assert lines[:2] == [b"Implementation of the 64 bits Mersenne Twister.", b"by Agguro - Adapted"]
    assert len(lines) == 100005 and lines[-3] == lines[-1] == b""
    assert re.fullmatch(rb"Execution time to generate and store 1000000 integers: [0-9]+\.[0-9]{9}s",
                        lines[-2])
    for row in lines[2:-3]:
        assert len(row) == 209
        if mode == "fixture":
            expected = ",".join(f"{next(oracle):20}" for _ in range(10)).encode()
            assert row == expected, (row, expected)
        else:
            fields = row.split(b",")
            assert len(fields) == 10
            for field in fields:
                n = int(field)
                assert 0 <= n <= MASK and field == b"%20d" % n
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], stdout=full, timeout=2).returncode == 1
print(binary, "all rows and failed output passed")
