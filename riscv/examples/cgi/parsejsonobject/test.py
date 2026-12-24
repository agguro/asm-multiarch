"""Feed exact CGI environments and synthetic form bodies."""
import json
import subprocess
import sys

binary = sys.argv[1]
header = b"Content-type: text/html\n\n"


def request(data, status=0, **extra):
    env = {"REQUEST_METHOD_X": "POST", "CONTENT_LENGTH_EXTRA": "0",
           "REQUEST_METHOD": "POST", "CONTENT_LENGTH": str(len(data)), **extra}
    result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary, "argument"], env=env, input=data,
                            capture_output=True, timeout=3)
    assert result.returncode == status and not result.stderr, result.stderr
    return result.stdout


assert request(b"name=Example+One&age=42") == header + b'{"name":"Example One","age":"42"}'
assert request(b"") == header + b"{}"
assert request(b"a=bextra", CONTENT_LENGTH="003") == header + b'{"a":"b"}'
for data in [b"a=&b=2", b"key=a=b", b"a=1&a=2", b"%20=%2B", b'=x', b'a="\\<>\0\n\xff',
             b"x=" + b"z"*65536, b"x=" + b"<"*(2**20-2)]:
    result = request(data)
    assert result.startswith(header) and b"<" not in result
    expected = [tuple(pair.split("=", 1)) for pair in data.decode("latin1").replace("+", " ").split("&")]
    assert json.loads(result[len(header):], object_pairs_hook=list) == expected
for method in ["GET", "POSTER", ""]:
    assert request(b"a=b", REQUEST_METHOD=method) == b""
for length in ["", "-1", "5", "1a", "1048577"]:
    assert request(b"a=b", 1, CONTENT_LENGTH=length) == b""
for data in [b"x", b"a=b&", b"&b=c", b"missing&b=c"]:
    assert request(data, 1) == b""
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], env={"REQUEST_METHOD": "POST", "CONTENT_LENGTH": "3"},
                          input=b"a=b", stdout=full, timeout=2).returncode == 1
print(binary, "JSON fields, escaping, boundaries and failures passed")
