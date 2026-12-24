"""Distinguish absent and empty CGI keys and compare complete HTML."""
from pathlib import Path
import subprocess
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from table_test import table

binary = sys.argv[1]
top = ("Content-type: text/html\n\n<!DOCTYPE html><html><head><title>CGI : Get URL parameters</title>"
       "</head><body><pre><h1>Get URL parameters</h1>")
for query in [None, "", "a=b", "vehicle=Bike&vehicle=Car", "a=+%20&b=<tag>&c==", "x=&k", "a="+"x"*4096]:
    env = {"QUERY_STRING_PREFIX": "ignore", "Z": ""}
    middle = ""
    if query is not None:
        env["QUERY_STRING"] = query
        middle = table(query) if query else "<b>no url parameters</b>"
    result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary, "extra"], env=env, timeout=2, capture_output=True, check=True)
    assert result.stdout == (top + middle + "</pre></body></html>").encode() and not result.stderr
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], env={}, stdout=full, timeout=2).returncode == 1
print(binary, "seven query cases and failed writes passed")
