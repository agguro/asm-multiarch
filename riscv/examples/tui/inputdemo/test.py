"""Check exact bytes and the shared input offset after draining a line."""
import subprocess
import sys
import tempfile

_, binary, variant, qemu, root = sys.argv
prompt = (b"Enter some text, only first 15 characters will be replied: "
          if variant == "archive" else b"Enter text (max 15 chars): ")
for data in [b"", b"\n", b"a\0b\n", b"x"*14+b"\n", b"x"*15+b"\n",
             b"x"*16, b"x"*1024+b"\nnext", b"a\nb\n"]:
    with tempfile.TemporaryFile() as stream:
        stream.write(data)
        stream.seek(0)
        run = subprocess.run([qemu, "-L", root, binary], stdin=stream, stdout=subprocess.PIPE,
                             check=True, timeout=3)
        line, _, rest = data.partition(b"\n")
        assert run.stdout == prompt + line[:15] + b"\n"
        assert stream.read() == rest
with tempfile.TemporaryDirectory() as path:
    import os
    fd = os.open(path, os.O_RDONLY)
    try:
        assert subprocess.run([qemu, "-L", root, binary], stdin=fd, capture_output=True,
                              timeout=3).returncode == 1
    finally:
        os.close(fd)
with open("/dev/full", "wb") as stream:
    assert subprocess.run([qemu, "-L", root, binary], stdout=stream, input=b"",
                          timeout=3).returncode == 1
print(binary, "eight line boundaries, read and write errors passed")
