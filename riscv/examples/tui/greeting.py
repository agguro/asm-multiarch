"""Run a target greeting with a pipe and with read-only stdout."""
import subprocess
import sys
import tempfile

qemu, root, binary, greeting = sys.argv[1:5]
failure = int(sys.argv[5]) if len(sys.argv) > 5 else 1
run = [qemu, "-L", root, binary]
out = subprocess.run(run, stdin=subprocess.DEVNULL, capture_output=True, timeout=4)
assert (out.returncode, out.stdout, out.stderr) == (0, (greeting+"\n").encode(), b""), out
with tempfile.TemporaryDirectory() as tmp:
    with open(tmp+"/empty", "xb"):
        pass
    with open(tmp+"/empty", "rb") as readonly:
        out = subprocess.run(run, stdin=subprocess.DEVNULL, stdout=readonly,
                             stderr=subprocess.PIPE, timeout=4)
        assert out.returncode == failure and not out.stderr, out
print(binary, "exact greeting and failed output passed")
