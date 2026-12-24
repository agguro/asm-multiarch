"""Exercise the CGI through local pipes with no inherited CGI state."""
from fractions import Fraction
from itertools import product
import json
from pathlib import Path
import subprocess
import sys

binary = Path(sys.argv[1])
command = [sys.argv[2], "-L", sys.argv[3], binary]
elf = subprocess.check_output(["readelf", "-lW", binary], text=True)
assert ("INTERP" in elf) == (binary.parent.name != "static")
if binary.parent.name == "static":
    assert "no relocations" in subprocess.check_output(
        ["readelf", "-rW", binary], text=True, env={"LC_ALL": "C"})


def request(body, status=0, **env):
    data = body.encode()
    result = subprocess.run([*command, "extra-argv"], input=data, capture_output=True,
                            env={"REQUEST_METHOD": "POST", "CONTENT_LENGTH": str(len(data)),
                                 **env}, timeout=2)
    assert result.returncode == status and not result.stderr, (body, result)
    return result.stdout.decode()


def polynomial(a, u, v):
    text = ""
    for k, symbol in zip([a, -a*(u+v), a*u*v], ["x²", "x", ""]):
        if not k:
            continue
        text += "-" if k < 0 else "+" if text else ""
        if not symbol or abs(k.numerator) != 1:
            text += str(abs(k.numerator))
        text += symbol
        if k.denominator != 1:
            text += "/" + str(k.denominator)
    return text


def equation(d, u, v):
    if d and u == v:
        return "if D<>0, x1 and x2 cannot be the equal."
    if not d and u != v:
        return "if D=0, x1 and x2 cannot be the different."
    if d == u == v == 0:
        return "ax²=0"
    a = Fraction(d, u-v) if d else Fraction(1)
    terms = [polynomial(k, u, v) for k in (a, -a)]
    if not d:
        return "".join(f"a({p})=0 for any a in R<br><br>" for p in terms)
    return "".join(f"{p}=0<br><br>" for p in terms)


def check(d, u, v, body=None):
    raw = request(body or f"d={d}&x1={u}&x2={v}")
    header, payload = raw.split("\n\n")
    assert header == "Content-type: text/html"
    expected = dict(d=str(d), x1=str(u), x2=str(v), equation=equation(d, u, v))
    assert json.loads(payload) == expected, (expected, payload)


for values in product([-6, -1, 0, 1, 8], range(-3, 4), range(-3, 4)):
    check(*values)
check(3, 0, -2, "x2=-02&d=%2B003&x1=-0")
check(1, 1, 2, "x1=%2b1&x2=2&d=1")
check(2**63-1, 1, 0)
check(-2**63, 0, 0)
check(-1, -2**63, -2**63)
check(1, 0, 1, "d=" + "0"*4083 + "1&x1=0&x2=1")
body = "d=1&x1=0&x2=1"
assert request(body + "extra", CONTENT_LENGTH=str(len(body))) == request(body)
for method in ["GET", "POSTER", ""]:
    assert request(body, REQUEST_METHOD=method) == ""
for length in ["", "-1", "0", "4097", "123abc", "20", "2"]:
    assert request(body, 1, CONTENT_LENGTH=length) == ""
for bad in ["", "d=1", body + "&", body + "&d=2", body + "&other=2",
            "d=-9223372036854775809&x1=0&x2=1", "d=-9223372036854775808&x1=1&x2=0",
            "x2=3&x1=1&d=", "d=%2B&x1=1&x2=2", "d=1&x1=-&x2=3",
            "d=1&x1=1&x2=0\0", "d=1&x1=1&x2=2x", "d=9223372036854775808&x1=0&x2=1",
            "d=3&x1=9223372036854775807&x2=-1", "d=0&x1=4000000000&x2=4000000000",
            "d=1&x1=5000000000&x2=4000000000", "d=1&x1=9223372036854775807&x2=2"]:
    assert request(bad, 1) == ""
with open("/dev/full", "wb") as full:
    assert subprocess.run(command, input=body.encode(), stdout=full, timeout=2,
                          env={"REQUEST_METHOD": "POST",
                               "CONTENT_LENGTH": str(len(body))}).returncode == 1
print(binary, "245 combinations plus encoding, boundary, error and overflow tests passed")
