"""Compare the hook word and exact binary fractions at significand edges."""
from pathlib import Path
import struct
import subprocess
import sys
import tempfile

qemu, root, *programs = sys.argv[1:]
for program in programs:
    words = [0xdeadbeefcafebabe]
    if Path(program).name == "external":
        words += [0, 1, 2**23-1, 2**23, 2**52-1, 2**52, 2**63, 2**64-1]
    cases = [(seed, word) for seed in (42, 0, 2**64-1) for word in words]
    with tempfile.TemporaryFile() as stream:
        for case in cases:
            stream.write(struct.pack("<QQ", *case))
        stream.seek(0)
        data = subprocess.check_output([qemu, "-L", root, program], stdin=stream, timeout=5)
    assert len(data) == 48*len(cases)
    for (seed, word), row in zip(cases, struct.iter_unpack("<QQQQf4xd", data)):
        assert not seed or row[0] == seed
        assert row[1:] == (word, word, word >> 32, word % 2**23 / 2**23, word % 2**52 / 2**52)
    print(program, len(cases), "hook and scalar view cases passed")
