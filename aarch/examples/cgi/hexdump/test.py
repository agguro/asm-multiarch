"""Compare both columns for every byte, row edges and the body limit."""
import subprocess
import sys

binary = sys.argv[1]
header = "Content-type: text/html\n\n"
top = ('<!DOCTYPE html><html><head><title>Show RAW POST DATA</title></head><body>'
       '<pre><div id="chars" style="float:left;margin-right:100px;">')
middle = '</div><div id="hex" style="float:left; border-left: 1px solid #ccc;padding-left: 10px;">'
bottom = "</div></pre></body></html>"


def request(data, method="POST", size=None, status=0):
    env = {"REQUEST_METHOD": method, "CONTENT_LENGTH": str(len(data) if size is None else size)}
    result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], env=env, input=data, capture_output=True, timeout=5)
    assert result.returncode == status and not result.stderr
    return result.stdout.decode()


def column(data, hex_view):
    pieces = []
    for i, b in enumerate(data, 1):
        pieces.append(f" {b:02X}" if hex_view else f"&#x{b if 32 <= b <= 126 else 46:02X};")
        if i % 32 == 0:
            pieces.append("<br />")
    return "".join(pieces)


for n in [0, 1, 31, 32, 33, 256, 1048575, 1048576]:
    data = (bytes(range(256))*4096)[:n]
    assert request(data) == header + top + column(data, False) + middle + column(data, True) + bottom
assert request(b"", size=1048577) == header + "This file is too long, sorry."
assert request(b"", method="GET") == ""
assert request(b"x", size=2, status=1) == ""
assert request(b"", size="-1", status=1) == ""
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], input=b"x", env={"REQUEST_METHOD": "POST", "CONTENT_LENGTH": "1"},
                          stdout=full, timeout=5).returncode == 1
print(binary, "all bytes, row edges, empty body, limit and failures passed")
