"""Use only disposable empty, populated and blocked SQLite paths."""
from pathlib import Path
import re
import sqlite3
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
command = [binary]
if len(sys.argv) > 2:
    tool = sys.argv[2]
    options = (["--dump-instr=yes", "--collect-jumps=yes",
                f"--callgrind-out-file={binary.parent}/callgrind.%p"] if tool == "callgrind" else
               ["--leak-check=full", "--errors-for-leak-kinds=definite", "--error-exitcode=77"])
    command = ["valgrind", "-q", "--tool="+tool, *options, binary]
refs = ("More info can be found at: http://www.sqlite.org/c3ref/open.html and "
        "http://www.sqlite.org/c3ref/close.html\n")


def run(fails=False):
    p = subprocess.run(command, cwd=tmp, capture_output=True, timeout=4, text=True)
    assert p.returncode == int(fails) and not p.stderr, p
    if fails:
        assert p.stdout.startswith("The database 'test.sqlite' could not be created\n")
        assert re.search(r"The error returned is: \d+ - .+\.\n", p.stdout)
        assert p.stdout.endswith(refs)
    else:
        assert p.stdout == "The database 'test.sqlite' is successfully opened\n"+refs


with tempfile.TemporaryDirectory(dir=binary.parent) as tmp:
    path = Path(tmp, "test.sqlite")
    run()
    assert path.is_file()
    db = sqlite3.connect(path)
    db.execute("CREATE TABLE sample (n INTEGER)")
    db.execute("INSERT INTO sample VALUES (42)")
    db.commit()
    db.close()
    original = path.read_bytes()
    run()
    assert original == path.read_bytes()
    with open("/dev/full", "wb") as stream:
        assert subprocess.run([binary], cwd=tmp, stdout=stream, timeout=1).returncode == 1
    path.unlink()
    path.mkdir()
    run(True)
print(binary, "create, unchanged populated file, failed flush and SQLite diagnostic passed")
