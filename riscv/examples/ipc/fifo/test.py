"""Synchronize reads explicitly because a FIFO is a byte stream."""
from pathlib import Path
import select
import subprocess
import sys
import tempfile

root = Path(sys.argv[1]).resolve()


def expect(stream, target):
    data = b""
    while len(data) < len(target):
        assert select.select([stream], [], [], 1)[0], (data, target)
        more = stream.read(len(target)-len(data))
        assert more
        data += more
    assert data == target, (data, target)


waiting = {"tick": b"waiting for writers...\n", "speak": b"waiting for readers...\n"}
with tempfile.TemporaryDirectory(dir=root) as tmp:
    path = Path(tmp, "fifo-buffer")
    for first in waiting:
        children = {}
        try:
            for name in (first, "speak" if first == "tick" else "tick"):
                p = subprocess.Popen([sys.argv[2], "-L", sys.argv[3], root/name/name], env={}, cwd=tmp, stdin=subprocess.PIPE,
                                     stdout=subprocess.PIPE, bufsize=0)
                children[name] = p
                expect(p.stdout, waiting[name])
                assert path.is_fifo()
            writer, reader = children["speak"], children["tick"]
            expect(writer.stdout, b"got a reader--type some stuff\n")
            expect(reader.stdout, b"got a writer\n")
            for n in (1, 10, 99, 100, 299, 300, 3):
                data = b"x"*n
                writer.stdin.write(data+b"\n")
                expect(writer.stdout, f"speak: wrote {n} bytes\n".encode())
                expect(reader.stdout, f'tick: read {n} bytes: "'.encode()+data+b'"\n')
            if first == "tick":
                writer.stdin.write(b"\n")
            else:
                writer.stdin.write(b"tail")
                writer.stdin.close()
                expect(writer.stdout, b"speak: wrote 4 bytes\n")
                expect(reader.stdout, b'tick: read 4 bytes: "tail"\n')
            expect(reader.stdout, b'tick: read 0 bytes: ""\n')
            for child in children.values():
                assert child.wait(timeout=1) == 0 and not child.stdout.read()
            assert not path.exists()
        finally:
            for child in children.values():
                if child.poll() is None:
                    child.kill()
                child.wait()
    path.write_bytes(b"untouched")
    for name in waiting:
        assert subprocess.run([sys.argv[2], "-L", sys.argv[3], root/name/name], env={}, cwd=tmp, timeout=1).returncode == 1
        assert path.read_bytes() == b"untouched"
    target = Path(tmp, "target")
    path.rename(target)
    path.symlink_to(target)
    for name in waiting:
        assert subprocess.run([sys.argv[2], "-L", sys.argv[3], root/name/name], env={}, cwd=tmp, timeout=1).returncode == 1
        assert path.is_symlink() and target.read_bytes() == b"untouched"
print(root.name, "both startup orders, 1..300 byte edges, blank line, EOF and collision passed")
