from pathlib import Path
import select
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
command = [sys.argv[2], "-L", sys.argv[3], binary]
name = "lockdemo.c" if binary.parent.name == "subtree" else "lockdemo.lock"
prompt = b"Press <RETURN> to try to get lock: "
trying = b"Trying to get lock..."
acquired = b"got lock\nPress <RETURN> to release lock: "
children = []


def expect(p, data):
    assert select.select([p.stdout], [], [], 1)[0]
    assert p.stdout.read(len(data)) == data


def begin(*args):
    p = subprocess.Popen([*command, *args], env={}, cwd=tmp, stdin=subprocess.PIPE, stdout=subprocess.PIPE, bufsize=0)
    children.append(p)
    expect(p, prompt)
    p.stdin.write(b"\n")
    expect(p, trying)
    return p


def release(p):
    assert p.communicate(b"\n", timeout=1)[0] == b"unlocked\n" and p.returncode == 0


with tempfile.TemporaryDirectory(dir=binary.parent) as tmp:
    path = Path(tmp, name)
    result = subprocess.run(command, env={}, cwd=tmp, capture_output=True, timeout=1)
    assert result.returncode == 1 and result.stderr == b"::open error\n"
    target = Path(tmp, "target")
    target.write_bytes(b"synthetic")
    path.symlink_to(target)
    result = subprocess.run(command, env={}, cwd=tmp, capture_output=True, timeout=1)
    assert result.returncode == 1 and result.stderr == b"::open error\n"
    path.unlink()
    path.write_bytes(b"synthetic")
    if len(sys.argv) > 4:
        subprocess.run(["valgrind", "--tool=callgrind", "--dump-instr=yes", "--collect-jumps=yes",
                        f"--callgrind-out-file={binary.parent}/callgrind.out", binary],
                       input=b"\n\n", cwd=tmp, check=True, timeout=5)
        sys.exit()
    try:
        a, b = begin("reader"), begin("reader")
        expect(a, acquired)
        expect(b, acquired)
        writer = begin()
        assert not select.select([writer.stdout], [], [], .08)[0]
        release(a)
        assert not select.select([writer.stdout], [], [], .08)[0]
        release(b)
        expect(writer, acquired)
        other = begin()
        assert not select.select([other.stdout], [], [], .08)[0]
        release(writer)
        expect(other, acquired)
        release(other)
        assert path.read_bytes() == b"synthetic"
    finally:
        for p in children:
            if p.poll() is None:
                p.kill()
            p.wait()
print(name, "two readers, two writers, missing and unchanged file passed")
