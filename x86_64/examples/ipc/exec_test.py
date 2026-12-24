"""Use synthetic parent variables and a separate, empty working directory."""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()


def check(expected):
    with tempfile.TemporaryDirectory(dir=binary.parent) as tmp:
        env = {"TESTVAR": "wrong", "UNRELATED": "synthetic"}
        proc = subprocess.run([binary], env=env, cwd=tmp, capture_output=True, timeout=2)
        assert (proc.returncode, proc.stdout, proc.stderr) == (0, expected, b""), proc
        alone = shutil.copy(binary, tmp)
        proc = subprocess.run([alone], env={}, cwd=tmp, capture_output=True, timeout=2)
        assert (proc.returncode, proc.stdout, proc.stderr) == (127, b"", b"execve error\n")
    print(binary.name, binary.parent, "companion and missing executable passed")
