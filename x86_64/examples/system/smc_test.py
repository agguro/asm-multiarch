from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
first = binary.name == "smc_example1"
before = b"Hello World!\n" if first else b""
success = b"This code was modified!\n" if first else b"mprotect output value 0.\ncopied code executed!\n"
error = b"syscall mprotect error\n" if first else b"mprotect failure.\n"
with tempfile.TemporaryDirectory() as tmp:
    for fail in (False, True):
        trace = ["strace", "-e", "trace=mprotect"]
        if fail:
            trace += ["-e", "inject=mprotect:error=EACCES:when=1"]
        p = subprocess.run([*trace, binary], cwd=tmp, capture_output=True, timeout=2)
        assert p.returncode == int(fail) and p.stdout == before + (error if fail else success), p
        assert b"PROT_READ|PROT_EXEC" in p.stderr and b"PROT_WRITE|PROT_EXEC" not in p.stderr
        assert (b"INJECTED" in p.stderr) == fail
print(binary, "copy and denied protection passed")
