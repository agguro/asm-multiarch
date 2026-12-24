"""Compare byte strings in both orders and reject malformed input."""
import subprocess
import sys

binary = sys.argv[1:]


def run(*args):
    result = subprocess.run([*binary, *args], check=True, capture_output=True, timeout=2)
    assert not result.stderr
    return result.stdout


for address in ["0.0.0.0", "127.0.0.1", "192.000.002.001", "255.255.255.255",
                "171.205.239.16", "1.2.3.4", "203.0.113.255"]:
    packed = bytes(map(int, address.split(".")))
    assert run(address) == f"{packed.hex()}\n{packed[::-1].hex()}\n".upper().encode()
for args in [(), ("1.2.3.4", "more"), ("",), ("1234567",), ("1.2.3.4.5",),
             ("1.2.3.4.",), ("1.2..111",), ("0000.1.2.3",), ("1.2.3.256",),
             ("-1.2.3.4",), ("1.2.3.4 ",), ("123.123.123.1234",)]:
    assert run(*args) == b"usage: ip2hex ipaddress\nwhere ipaddress is xxx.xxx.xxx.xxx\n"
with open("/dev/full", "wb") as full:
    assert subprocess.run([*binary, "1.2.3.4"], stdout=full, timeout=2).returncode == 1
print(binary, "byte orders, usage and failed output passed")
