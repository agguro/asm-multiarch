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
        return subprocess.run([*trace, binary], cwd=root, env={"TEST": "unused"},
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
    p = run("/usr/bin/strace", "-f", "-v", "-e", "trace=execve,wait4")
    assert expected.encode() in p.stderr and wait in p.stderr, p
    if creating and not Path("/usr/bin/zip").exists():
        assert p.returncode == 127 and b"execve error" in p.stderr, p
        assert not (root / "example.zip").exists()
        print("SKIP archive creation, /usr/bin/zip missing")
    else:
        assert p.returncode == 0 and target.read_bytes() == payload, p
        if creating:
            with zipfile.ZipFile(root / "example.zip") as z:
                assert z.read(member) == payload and z.testzip() is None
    p = run("/usr/bin/strace", "-f", "-e", "trace=fork", "-e", "inject=fork:error=EAGAIN")
    assert p.returncode == 1 and b"fork error" in p.stderr, p
print(binary, "launcher checks passed")
