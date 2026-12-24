"""Always run both commands in a disposable, synthetic directory."""
from pathlib import Path
import subprocess
import sys
import tempfile
sys.path.insert(0, "..")
from pipe_test import check, limit_descriptors

binary = Path(sys.argv[1]).resolve()
if binary.parent.name == "archive":
    check(Path("expected.txt").read_bytes(), b"pipe call error")
else:
    with tempfile.TemporaryDirectory(dir=binary.parent) as tmp:
        cwd = Path(tmp)
        def run(**kwargs):
            return subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=cwd, env={}, stderr=subprocess.PIPE, timeout=2, **kwargs)
        for n in (0, 3, 23):
            for i in range(n):
                (cwd / f"sample {i}").touch()
            (cwd / ".hidden").touch()
            result = run(stdout=subprocess.PIPE)
            assert result.returncode == 0 and not result.stderr and result.stdout == f"{n}\n".encode()
        result = run(stdout=subprocess.PIPE, preexec_fn=limit_descriptors)
        assert result.returncode == 1 and result.stderr == b"pipe error\n"
        with open("/dev/full", "wb") as stream:
            assert run(stdout=stream).returncode == 1
        print(binary, "three isolated entry counts and both failures passed")
