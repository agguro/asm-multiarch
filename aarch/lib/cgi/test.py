"""Use only synthetic environments and pipe input."""
import subprocess
import sys

for method, length, body, status in (
    ("GET", "1", b"A", 1), ("POST", "9", b"", 2),
    ("POST", "7", b"A", 3), ("POST", "-1", b"", 3),
    ("POST", "", b"", 3), ("POST", "0", b"", 0),
    ("POST", "8", b"a\0bcdefg!", 0),
):
    env = {"REQUEST_METHOD_X": "GET", "REQUEST_METHOD": method, "CONTENT_LENGTH": length}
    p = subprocess.run([sys.argv[1], "-L", sys.argv[2], sys.argv[3]], env=env, input=body, capture_output=True, timeout=1)
    assert p.returncode == status and not p.stderr
    assert p.stdout == (b"" if status else body[:int(length)])
print(sys.argv[3], "seven POST cases passed")
