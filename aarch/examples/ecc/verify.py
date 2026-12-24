"""Run an ECC example and its independent binary record probe under QEMU."""
from pathlib import Path
import subprocess
import sys
import tempfile

qemu, root, path, config = sys.argv[1:]
command = [qemu, "-L", root]


def verify(line, records, expected):
    p = subprocess.run(command+[path], capture_output=True, timeout=5)
    assert (p.returncode, p.stdout, p.stderr) == (0, line, b""), p
    with open("/dev/full", "wb") as stream:
        p = subprocess.run(command+[path], stdout=stream, stderr=subprocess.PIPE, timeout=5)
        assert p.returncode == 1 and not p.stderr, p
    with tempfile.TemporaryFile() as stream:
        stream.write(records)
        stream.seek(0)
        p = subprocess.run(command+[Path(path).with_name("probe")], stdin=stream,
                           capture_output=True, timeout=5)
        assert p.returncode == 0 and not p.stderr and p.stdout == expected, path
    print(path, len(expected), "probe results, stdout and failed write passed")
