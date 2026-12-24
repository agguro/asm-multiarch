"""Exercise the local fixture only. C, E and F trace close, end and free."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
fixture = binary.parent / "fixture"
assert (fixture / "libmysqlclient.so").is_file()
error = b"MySQL error: fixture error\n"
with tempfile.TemporaryDirectory() as tmp:
    def check(fault, status, out, err, args=("--local",), stream=subprocess.PIPE):
        env = {"FAULT": fault, "LD_LIBRARY_PATH": str(fixture), "LD_BIND_NOW": "1"}
        p = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary, *args], cwd=tmp, env=env, stdout=stream,
                           stderr=subprocess.PIPE, timeout=3)
        assert (p.returncode, p.stdout, p.stderr) == (status, out, err), (fault, p)

    for args in ((), ("--wrong",), ("--local", "extra")):
        check("", 2, b"", b"Use --local only in a disposable fixture directory.\n", args)
    check("L", 1, b"", b"MySQL library could not be initialized\n")
    check("I", 1, b"", b"MySQL init object failed\nE")
    check("C", 1, b"", error + b"CE")
    if binary.name == "mysqlserverinfo":
        check("", 0, b"MySQL server info: fixture-9\n", b"CE")
        check("V", 1, b"", error + b"CE")
        cleanup = b"CE"
    else:
        cleanup = b"FCE"
        for fault in "QER":
            check(fault, 1, b"", error + b"CE")
        check("Z", 0, b"", cleanup)
        if binary.name == "mysqluuid":
            value = b"01234567-89ab-1def-8123-456789abcdef\n"
            check("", 0, value, cleanup)
            check("F", 1, value, error + cleanup)
        else:
            check("", 0, b"alpha\ntest%db\n", cleanup)
            check("N", 0, b"alpha\nNULL\n", cleanup)
            check("F", 1, b"alpha\n", error + cleanup)
    with open("/dev/full", "wb") as stream:
        check("", 1, None, cleanup, stream=stream)
    if binary.parent.name == "runtime":
        fixture = binary.parent / "missing"
        assert (fixture / "libmysqlclient.so").is_file()
        check("", 1, b"", b"MySQL client library or required function unavailable.\n")
print(binary, "session tests passed")
