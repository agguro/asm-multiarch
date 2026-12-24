"""Use a fresh key file. Remove only the set identified by our creator."""
import ctypes as c
import errno
import os
import pty
import termios
import time
from pathlib import Path
import select
import subprocess
import sys
import tempfile

root = Path(sys.argv[1]).resolve()
demo = root/"semdemo/semdemo"
remove = root/"semrm/semrm"
lib = c.CDLL(None, use_errno=True)
children = []


def expect(p, data):
    assert select.select([p.stdout], [], [], 2)[0]
    assert p.stdout.read(len(data)) == data


def begin():
    p = subprocess.Popen([demo], cwd=tmp, stdin=subprocess.PIPE, stdout=subprocess.PIPE, bufsize=0)
    children.append(p)
    expect(p, b"Press return to lock: \n")
    p.stdin.write(b"\n")
    expect(p, b"Trying to lock...\n")
    return p


def cleanup():
    return subprocess.run([remove], cwd=tmp, capture_output=True, timeout=1)


with tempfile.TemporaryDirectory(dir=root) as tmp:
    file = Path(tmp, "semdemo")
    receipt = Path(tmp, ".semdemo.id")
    assert cleanup().returncode == 1
    file.touch()
    key = lib.ftok(bytes(file), ord("J"))
    assert key > 0 and lib.semget(key, 1, 0) == -1 and c.get_errno() == errno.ENOENT
    receipt.write_bytes(b"untouched")
    result = subprocess.run([demo], input=b"", cwd=tmp, capture_output=True, timeout=1)
    assert result.returncode == 1 and receipt.read_bytes() == b"untouched"
    assert lib.semget(key, 1, 0) == -1 and c.get_errno() == errno.ENOENT
    receipt.unlink()
    try:
        a = begin()
        locked = b"Locked.\nPress return to unlock: \n"
        expect(a, locked)
        semid = lib.semget(key, 1, 0)
        assert semid >= 0 and semid == int.from_bytes(receipt.read_bytes(), "little")
        receipt.rename(Path(tmp, "saved"))
        try:
            assert cleanup().returncode == 1
            assert lib.semget(key, 1, 0) == semid
        finally:
            Path(tmp, "saved").rename(receipt)
        b = begin()
        assert not select.select([b.stdout], [], [], .1)[0]
        a.stdin.close()
        assert a.wait(timeout=1) == 1
        expect(b, locked)
        assert b.communicate(b"\n", timeout=1)[0] == b"Unlocked.\n" and b.returncode == 0
        assert lib.semctl(semid, 0, 12) == 1  # GETVAL after balanced SEM_UNDO
        master, slave = pty.openpty()
        try:
            original = termios.tcgetattr(slave)
            t = subprocess.Popen([demo], cwd=tmp, stdin=slave, stdout=subprocess.PIPE, bufsize=0)
            children.append(t)
            expect(t, b"Press return to lock: \n")
            deadline = time.monotonic() + 1
            while termios.tcgetattr(slave)[3] & (termios.ICANON | termios.ECHO):
                assert time.monotonic() < deadline
                time.sleep(.005)
            os.write(master, b"ignored\n")
            expect(t, b"Trying to lock...\n" + locked)
            t.terminate()
            assert t.wait(timeout=1) == 1
            assert termios.tcgetattr(slave) == original
            assert lib.semctl(semid, 0, 12) == 1
        finally:
            os.close(slave)
            os.close(master)
    finally:
        for p in children:
            if p.poll() is None:
                p.kill()
            p.wait()
        if receipt.exists():
            assert cleanup().returncode == 0
    assert not receipt.exists()
    assert lib.semget(key, 1, 0) == -1 and c.get_errno() == errno.ENOENT
print(root.name, "rollback, removal guard, contention, SEM_UNDO, unlock, PTY restoration and cleanup passed")
