"""Trace only synthetic environments and the reviewed sibling programs."""
from pathlib import Path
import json
import shutil
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
command = [shutil.which(sys.argv[2]), "-L", str(Path(sys.argv[3]).resolve())]


def check(helper, argv, envp, expected):
    with tempfile.TemporaryDirectory(dir=binary.parent) as tmp:
        trace = Path(tmp, "trace")
        env = {"TESTVAR": "wrong", "UNRELATED": "synthetic"}
        proc = subprocess.run(["strace", "-f", "-s", "4096", "-v", "-e", "execve",
                               "-o", trace, *command, binary], cwd=tmp, env=env,
                              capture_output=True, timeout=5)
        assert (proc.returncode, proc.stdout, proc.stderr) == (0, expected, b""), proc
        path = str(binary.parent) + "/" + helper
        call = f"execve({json.dumps(path)}, {json.dumps(argv)}, {json.dumps(envp)}"
        assert call in trace.read_text(), call
        alone = shutil.copy(binary, tmp)
        proc = subprocess.run([*command, alone], cwd=tmp, env={}, capture_output=True, timeout=5)
        assert (proc.returncode, proc.stdout, proc.stderr) == (127, b"", b"execve error\n"), proc
    print(binary, "sibling execve vectors, output and missing executable passed")
