"""Compare the declared byte length, encoded text and independent table view."""
from html import escape
from pathlib import Path
import subprocess
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from table_test import table

binary = sys.argv[1]
for body in ["", "a=b", "a=10&b=20&c=30", "x=<tag>&f=+%20", "a=b=c&x=&x=1", "x="+"z"*4096]:
    length = str(len(body)).zfill(3)
    env = {"CONTENT_LENGTH_OTHER": "999", "CONTENT_LENGTH": length}
    expected = ("Content-type: text/html\n\n<!DOCTYPE html><html><head><title>CGI : Get POST parameters"
                "</title></head><body><pre><h1>Get POST parameters</h1><br /><span>\n"
                f"CONTENT_LENGTH: <i><b>{length}</b></i> bytes.</span><br /><span>"
                f"parameters stripped from HTTP header: <i><b>{escape(body, quote=False)}</b></i>"
                "</span><br /><br />" + table(body) + "</pre></body></html>")
    result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary, "argument"], env=env, input=(body+"extra").encode(),
                            check=True, capture_output=True, timeout=2)
    assert result.stdout == expected.encode() and not result.stderr
for length in [None, "", "-1", "1a", "4", "1048577"]:
    env = {} if length is None else {"CONTENT_LENGTH": length}
    result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], env=env, input=b"a=b", capture_output=True, timeout=2)
    assert result.returncode == 1 and not result.stdout and not result.stderr
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], env={"CONTENT_LENGTH": "3"}, input=b"a=b",
                          stdout=full, timeout=2).returncode == 1
print(binary, "length, body, table and error tests passed")
