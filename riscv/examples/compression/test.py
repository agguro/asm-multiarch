import shutil
from pathlib import Path
import subprocess
import sys
import tempfile
import zipfile

binary = Path(sys.argv[1]).resolve()
payload = b"fixture\x00\xff\n"
with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    def run(*trace):
        return subprocess.run([*trace, shutil.which(sys.argv[2]), "-L", sys.argv[3], binary], cwd=root, env={"TEST": "unused"},
                              stdin=subprocess.DEVNULL, capture_output=True, timeout=3)

    docx = binary.name.endswith("_docx_hack")
    wait = b"wait4(-1," if docx else b"wait4(0,"
    creating = binary.name.startswith("zip")
    if creating:
        member = "example/sub/file"
        target = root / member
        target.parent.mkdir(parents=True)
        target.write_bytes(payload)
        name = "zip" if docx else "/usr/bin/zip"
        expected = f'execve("/usr/bin/zip", ["{name}", "-r", "example.zip", "example/"], [])'
    else:
        if docx:
            source = root / "testdoc.docx"
            member = "word/document.xml"
            target = root / "testdoc.docx-unzip" / member
            payload = b"<document>fixture</document>"
            expected = 'execve("/usr/bin/unzip", ["unzip", "testdoc.docx", "-d", "testdoc.docx-unzip"], [])'
        else:
            member = "example/sub/file"
            source = root / "example.zip"
            target = root / "example/sub/file"
            target.parent.mkdir(parents=True)
            target.write_bytes(b"old")
            expected = 'execve("/usr/bin/unzip", ["/usr/bin/unzip", "-o", "example.zip"], [])'
        assert run().returncode == 9
        source.write_bytes(b"invalid")
        assert run().returncode == 9
        with zipfile.ZipFile(source, "w", zipfile.ZIP_DEFLATED) as z:
            z.writestr(member, payload)
    p = run("/usr/bin/strace", "-ff", "-o", "calls", "-v", "-e", "trace=execve,wait4,clone")
    traces = [file.read_bytes() for file in root.glob("calls.*")]
    assert any(expected.encode() in trace for trace in traces), traces
    assert any(wait in trace for trace in traces), traces
    if creating and not Path("/usr/bin/zip").exists():
        assert p.returncode == 127 and b"execve error" in p.stderr, p
        assert not (root / "example.zip").exists()
        print("SKIP archive creation, /usr/bin/zip missing")
    else:
        assert p.returncode == 0 and target.read_bytes() == payload, p
        if creating:
            with zipfile.ZipFile(root / "example.zip") as z:
                assert z.read(member) == payload and z.testzip() is None
    # Count host clone calls up to the process creation, skipping QEMU threads.
    parent = next(trace for trace in traces if wait in trace)
    clones = [line for line in parent.splitlines() if line.startswith(b"clone(")]
    ordinal = next(i for i, line in enumerate(clones, 1) if b"SIGCHLD" in line)
    p = run("/usr/bin/strace", "-f", "-e", "trace=clone", "-e",
            f"inject=clone:error=EAGAIN:when={ordinal}")
    assert p.returncode == 1 and b"fork error" in p.stderr and b"INJECTED" in p.stderr, p
print(binary, "launcher checks passed")
