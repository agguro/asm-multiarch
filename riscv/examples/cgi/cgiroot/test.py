"""Run only in synthetic directories, with an empty environment."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
header = b"Content-type: text/html\n\n"
with tempfile.TemporaryDirectory() as work:
    root = Path(work).resolve()
    for path in [root, root / "space here", root / ("x" * 190)]:
        path.mkdir(exist_ok=True)
        result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=path, env={}, check=True, capture_output=True, timeout=2)
        assert not result.stderr and result.stdout == header + bytes(path) + b"\0"
    removed = root / "removed"
    removed.mkdir()
    result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], env={}, cwd=removed, preexec_fn=removed.rmdir,
                            capture_output=True, timeout=2)
    assert result.returncode == 1 and result.stderr == b"[cgiroot error] getcwd failed\n"
    assert result.stdout == header + b"Error 500: Internal Server Error\n"
    with open("/dev/full", "wb") as full:
        assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], env={}, cwd=root, stdout=full, timeout=2).returncode == 1
print(binary.name, "directory growth, removed directory and failed write passed")
