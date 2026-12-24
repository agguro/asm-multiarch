"""Run the shared object client from a fresh directory, optionally under Callgrind."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
first = b"hello from mainprogram!\n"
expected = (first + b"hello from the library...\n" * 3 +
            b"hello again from mainprogram!\n" + first * 2 + b"end program\n")
exports = set(subprocess.check_output(
    [sys.argv[4]+"nm", "-D", "--defined-only", "-j", binary.parent / "libhello.so"], text=True).split())
assert exports == {"GetString", "GetStringPointer", "SetString", "SetStringPointer",
                   "WriteInternalString", "WriteExternalString", "hellostring",
                   "hellostring.pointer", "hellostring.length"}
with tempfile.TemporaryDirectory(dir=binary.parent) as work:
    direct = [binary] if "--callgrind" in sys.argv else [sys.argv[2], "-L", sys.argv[3], binary]
    command = direct
    if "--callgrind" in sys.argv:
        command = ["valgrind", "--quiet", "--tool=callgrind", "--dump-instr=yes",
                   "--collect-jumps=yes", "--callgrind-out-file=profile", binary]
    run = subprocess.run(command, cwd=work, env={}, capture_output=True, timeout=10)
    assert run.returncode == 0 and run.stdout == expected and not run.stderr, run
    if "--callgrind" in sys.argv:
        assert "events: Ir" in (Path(work) / "profile").read_text()
    with open("/dev/full", "wb") as full:
        run = subprocess.run(direct, cwd=work, env={}, stdout=full, stderr=subprocess.PIPE, timeout=1)
        assert run.returncode == 1 and not run.stderr
