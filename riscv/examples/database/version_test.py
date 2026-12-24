from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory() as tmp:
    env = {"LD_LIBRARY_PATH": str(binary.parent/"fixture"), "LD_BIND_NOW": "1"}
    p = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=tmp, env=env, capture_output=True, timeout=3)
    assert (p.returncode, p.stdout, p.stderr) == (0, b"MySQL client Version: fixture-8.5\n", b""), p
    with open("/dev/full", "wb") as stream:
        assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=tmp, env=env, stdout=stream, timeout=3).returncode == 1
    if binary.parent.name == "runtime":
        env["LD_LIBRARY_PATH"] = str(binary.parent/"missing")
        p = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=tmp, env=env, capture_output=True, timeout=3)
        assert p.returncode == 1 and not p.stdout
        assert p.stderr == b"MySQL client library or required function unavailable.\n"
print(binary, "fixture and failure checks passed")
