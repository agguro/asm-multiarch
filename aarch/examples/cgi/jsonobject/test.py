"""Check the two numeric member names and the historical text header."""
import json
from pathlib import Path
import subprocess
import sys

binary = Path(sys.argv[1])
basics = binary.parent.name == "basics"
field = "avalue" if basics else "value"
expected = dict(name="demo", website="https://example.invalid",
                email="emailaddress" if basics else "demo@example.invalid")
expected[field] = 7
for method in ["POST", "GET"]:
    result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], env={"REQUEST_METHOD": method}, input=b"",
                            capture_output=True, timeout=2, check=True)
    header, data = result.stdout.split(b"\n\n", 1)
    assert header == b"Content-type: text/html" and not result.stderr
    assert json.loads(data) == expected
    assert data == ("{ " + json.dumps(expected)[1:-1] + " }").encode()
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], env={}, stdout=full, timeout=2).returncode == 1
print(binary, "JSON schema, exact bytes and failed write passed")
