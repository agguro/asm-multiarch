from pathlib import Path
import sys
sys.path.insert(0, "..")
from pipe_test import check

quoted = Path(sys.argv[1]).parent.name == "quoted"
if quoted:
    child = [" CHILD: writing to the pipe", " CHILD: exiting"]
    parent = ["PARENT: reading from pipe", 'PARENT: read "this is the test sentence"']
else:
    child = ["Child - writing to pipe", "Child - exiting"]
    parent = ["Parent - reading from pipe...", "Parent - reads: this is the test sentence",
              "waiting for child", "done."]


def order(data):
    lines = data.decode().splitlines()
    assert sorted(lines) == sorted(child + parent)
    for group in (child, parent):
        assert [x for x in lines if x in group] == group
    assert lines.index(child[0]) < lines.index(parent[1])
    if not quoted:
        assert lines[-1] == "done."


check(order, b"Pipe error" if quoted else b"pipe error")
