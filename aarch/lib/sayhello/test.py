"""Check static and shared payload bytes and ELF segment permissions."""
from pathlib import Path
import subprocess
import sys

qemu, root, directory, cross = sys.argv[1:]
out = Path(directory).resolve()
expected = "Hello from Nasm.".encode("utf-16le") + bytes(3)
for binary, module in (("probe", "probe"), ("dynamic", "sayhello.so")):
    p = subprocess.run([qemu, "-L", root, "-E", "LD_LIBRARY_PATH="+str(out), out/binary],
                       capture_output=True, timeout=5)
    assert (p.returncode, p.stdout, p.stderr) == (0, expected, b""), p
    path = out/module
    data = path.read_bytes()
    assert data.count(expected) == 1
    offset = data.index(expected)
    headers = subprocess.check_output([cross+"readelf", "-Wl", path], text=True)
    matches = []
    for line in headers.splitlines():
        fields = line.split()
        if fields and fields[0] == "LOAD":
            start = int(fields[1], 16)
            if start <= offset and offset + len(expected) <= start + int(fields[4], 16):
                matches.append("".join(fields[6:-1]))
    assert len(matches) == 1 and "R" in matches[0] and "W" not in matches[0], matches
    print(path, "stable aligned greeting and read-only LOAD passed")
