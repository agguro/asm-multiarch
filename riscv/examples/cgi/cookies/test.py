"""Inspect synthetic CGI bytes without involving a browser or cookie store."""
from pathlib import Path
import subprocess
import sys

binary = Path(sys.argv[1])
basics = binary.name == "setcookie"
domain = "be" if basics else "org"
owner = "browser's" if basics else "browser"
expected = ("Set-Cookie:UserID=XYZ\nSet-Cookie:Password=******\n"
            f"Set-Cookie:Domain=www.agguro.{domain}\nSet-Cookie:Path=/\n"
            "Content-type: text/html\n\n"
            f"<pre>Check your {owner} cookies for UserID, Password, Domain and Path cookie</pre>")
for method in ["GET", "POST"]:
    result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], env={"REQUEST_METHOD": method}, input=b"",
                            capture_output=True, timeout=2, check=True)
    assert result.stdout == expected.encode() and not result.stderr
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], env={}, stdout=full, timeout=2).returncode == 1
assert f"/bin/{binary.name}" in Path(binary.name + ".html").read_text()
print(binary, "GET, POST, client path and failed write passed")
