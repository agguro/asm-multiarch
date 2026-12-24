"""Validate fixed relative paths without contacting an HTTP server."""
from pathlib import Path
import os
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
mode = binary.parent.name
asset = Path("review.png" if mode == "review" else "logo.png")
location = Path("downloads/logo.png" if mode == "subtree" else "logo.png")
header = (b"Content-type: application/octet-stream\n"
          b'Content-Disposition: attachment; filename="logo.png"\n\n')



with tempfile.TemporaryDirectory() as work:
    root = Path(work)
    path = root / location
    path.parent.mkdir(exist_ok=True)

    def invoke(*options):
        return subprocess.run([sys.argv[2], *options, "-L", sys.argv[3], binary], cwd=root, env={"REQUEST_METHOD": "POST"},
                              input=b"", timeout=2, capture_output=True)

    def rejected():
        result = invoke()
        assert result.returncode == 1
        assert result.stdout == b"Content-type: text/html\n\n<span>the file was not found</span>\n"
        assert result.stderr == f"[downloadfile] $[CGIROOT]/{location} not found error\n".encode()

    rejected()
    path.mkdir()
    rejected()
    path.rmdir()
    os.mkfifo(path)
    rejected()
    path.unlink()
    target = root / "other"
    target.write_bytes(b"synthetic")
    path.symlink_to(target)
    rejected()
    path.unlink()
    for data in [b"", asset.read_bytes(), bytes(range(256))*1025]:
        path.write_bytes(data)
        result = invoke()
        assert result.returncode == 0 and not result.stderr
        assert result.stdout == header + data
    with open("/dev/full", "wb") as full:
        assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=root, env={}, stdout=full, timeout=2).returncode == 1
    with path.open("wb") as stream:
        stream.truncate(128 << 20)
    result = invoke("-R", "64M")
    assert result.returncode == 1 and b"out of memory" in result.stderr, result.stderr
    assert result.stdout == b"Content-type: text/html\n\nError 500: Internal Server Error\n"
print(binary, "logo, empty, binary, missing, directory, FIFO, symlink, heap and write tests passed")
