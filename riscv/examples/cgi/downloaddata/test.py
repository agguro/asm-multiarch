"""Read the linked code independently. Treat response bytes only as data."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
header = (b"Content-type: application/octet-stream\n"
          b'Content-Disposition: attachment; filename="data.bin"\n\n')
with tempfile.TemporaryDirectory() as work:
    code = Path(work) / "code.bin"
    subprocess.run([os.environ["CROSS"] + "objcopy", "-O", "binary", "--only-section=.text", binary, code],
                   timeout=2, check=True)
    data = code.read_bytes()
    assert data
    for method in ["GET", "POST"]:
        result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=work, env={"REQUEST_METHOD": method},
                                input=b"", capture_output=True, timeout=2, check=True)
        assert result.stdout == header + data and not result.stderr
    assert not (Path(work) / "data.bin").exists()
    with open("/dev/full", "wb") as full:
        assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=work, env={}, stdout=full, timeout=2).returncode == 1
print(binary.name, len(data), "text bytes, GET, POST and failed output passed")
