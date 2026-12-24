"""Compare both linkage forms to bit counts and Hamming equations."""
from pathlib import Path
from struct import iter_unpack
import subprocess
import sys

qemu, root, directory, nm = sys.argv[1:]
out = Path(directory).resolve()
exports = set("parity parity64 checkparitybit checkparity checkparity63 hamming84".split())
for suffix, options in (("a", []), ("so", ["-D"])):
    table = subprocess.check_output([nm, *options, "-g", "--defined-only",
                                     out / ("libecc."+suffix)], text=True)
    assert {line.split()[-1] for line in table.splitlines() if " T " in line} == exports
for name in ("probe", "dynamic"):
    data = subprocess.check_output([qemu, "-L", root, "-E", "LD_LIBRARY_PATH="+str(out),
                                    out/name], timeout=5)
    assert len(data) == 4096*24
    for i, record in enumerate(iter_unpack("<6I", data)):
        n, convention = i >> 4, i & 1
        bit = n.bit_count() % 2
        assert record[:5] == (bit, bit) + (bit == convention,)*3
        code = record[-1]
        assert code < 256 and code.bit_count() % 2 == 0
        assert (code >> 5 & 1)*8 + (code >> 1 & 7) == n & 15
        for mask in (1, 2, 4):
            assert sum(code >> (8-j) & 1 for j in range(1, 8) if j & mask) % 2 == 0
    print(out/name, "4096 cases passed")
