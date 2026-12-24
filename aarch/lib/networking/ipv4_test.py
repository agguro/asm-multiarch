"""Check the full parser input after every call, including the terminator."""
import struct
import subprocess
import sys
import tempfile

qemu, root, binary = sys.argv[1:]
expected = bytearray()
records = bytearray()


def case(text, parts=None):
    raw = text.encode().ljust(16, b"\0")
    assert len(raw) == 16
    records.extend(raw)
    value = int.from_bytes(bytes(parts), "big") if parts else -1
    reverse = int.from_bytes(bytes(parts), "little") if parts else 0xffffffff
    expected.extend(raw+struct.pack("<qQ", value, reverse))


for i in range(4):
    for octet in range(256):
        parts = [192, 0, 2, 1]
        parts[i] = octet
        case(".".join(f"{n:03}" for n in parts), parts)
    for bad in ["", "256", "1234", "-1", "a", "+9", "2 "]:
        fields = ["100"]*4
        fields[i] = bad
        case(".".join(fields))
case("255.255.255.255", [255]*4)
case("0.0.0.0", [0]*4)
with tempfile.TemporaryFile() as stream:
    stream.write(records)
    stream.seek(0)
    assert subprocess.check_output([qemu, "-L", root, binary], stdin=stream, timeout=5) == expected
print(binary, len(records)//16, "parser, unchanged input and byte order checks passed")
