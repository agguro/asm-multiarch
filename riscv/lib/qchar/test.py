"""Exercise both target links and verify the exported symbol set."""
from pathlib import Path
import subprocess
import sys

qemu, root, directory, cross = sys.argv[1:]
out = Path(directory).resolve()
table = subprocess.check_output([cross+"nm", "-D", "--defined-only", out/"qchar.so"], text=True)
assert {row.split()[-1] for row in table.splitlines()} == {"getunicode", "setunicode"}
for name in ("probe", "dynamic"):
    p = subprocess.run([qemu, "-L", root, "-E", "LD_LIBRARY_PATH="+str(out), out/name],
                       capture_output=True, timeout=5)
    assert (p.returncode, p.stdout, p.stderr) == (0, b"", b""), p
    print(out/name, "65536 unaligned units and preserved upper bits passed")
