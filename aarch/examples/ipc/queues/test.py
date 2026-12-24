"""Only interact with the queue created exclusively by this test's sender."""
import ctypes as c
import errno
from pathlib import Path
import select
import subprocess
import sys
import tempfile

root = Path(sys.argv[1]).resolve()
lib = c.CDLL(None, use_errno=True)
sender = [sys.argv[2], "-L", sys.argv[3], root/"kirk/kirk"]
receiver = [sys.argv[2], "-L", sys.argv[3], root/"spock/spock"]


def line(child):
    assert select.select([child.stdout], [], [], 1)[0]
    return child.stdout.readline()


with tempfile.TemporaryDirectory(dir=root) as tmp:
    file = Path(tmp, "kirk")
    assert subprocess.run(sender, env={}, cwd=tmp, capture_output=True, timeout=1).returncode == 1
    file.touch()
    key = lib.ftok(bytes(file), ord("B"))
    assert key > 0
    p = subprocess.Popen(sender, env={}, cwd=tmp, stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    r = None
    try:
        assert line(p) == b"Enter lines of text (max. 200 characters), ^D to quit:\n"
        assert lib.msgget(key, 0) >= 0
        clash = subprocess.run(sender, env={}, cwd=tmp, input=b"", capture_output=True, timeout=1)
        assert clash.returncode == 1 and clash.stderr == b"could not acquire a unique key\n"
        r = subprocess.Popen(receiver, env={}, cwd=tmp, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        assert line(r) == b"Spock: Ready to receive messages, captain.\n"
        for text in [b"hello", b"", b"a\0b", b"x"*199, b"y"*200]:
            p.stdin.write(text + b"\n")
            p.stdin.flush()
            assert line(r) == b'Spock: "' + text + b'"\n'
        p.stdin.close()
        assert p.wait(timeout=1) == 0
        assert r.communicate(timeout=1) == (b"", b"Identifier removed\n")
        assert r.returncode == 0
    finally:
        p.stdin.close()
        p.wait(timeout=2)
        if r and r.poll() is None:
            r.kill()
            r.wait()
    assert lib.msgget(key, 0) == -1 and c.get_errno() == errno.ENOENT
    large = subprocess.run(sender, env={}, input=b"z"*201+b"\n", capture_output=True, cwd=tmp, timeout=1)
    assert large.returncode == 1
    assert lib.msgget(key, 0) == -1 and c.get_errno() == errno.ENOENT
print(root.name, "ftok, collision, 0..200 bytes, removal and rejected oversize passed")
