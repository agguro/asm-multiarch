"""Exercise both byte streaming and the two errno formatters."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory() as tmp:
    path = Path(tmp) / "sample"
    def check(args, status, expected):
        run = subprocess.run([sys.argv[3], "-L", sys.argv[4], binary, *args], cwd=tmp, capture_output=True, timeout=4)
        assert (run.returncode, run.stdout, run.stderr) == (status, expected, b"")

    for args in [[], ["one", "two"]]:
        check(args, 2, b"usage: readfile filename\n")
    prefix = b"The program terminated with error: 0x"
    check([path], 1, prefix + b"2\n")
    check(["x"*300], 1, prefix + b"24\n")
    link = Path(tmp) / "loop"
    link.symlink_to("loop")
    check([link], 1, prefix + b"28\n")
    for data in [b"", b"X", b"\x00\xff\n", bytes(range(256))*17]:
        path.write_bytes(data)
        check([path], 0, data + (b"\n" if data else b""))
    with open("/dev/full", "wb") as full:
        assert subprocess.run([sys.argv[3], "-L", sys.argv[4], binary, path], stdout=full, timeout=4).returncode == 1
print(binary, "ten usage, path, byte and output cases passed")
