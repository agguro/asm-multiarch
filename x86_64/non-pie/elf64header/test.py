from pathlib import Path
import struct
import subprocess
import sys
import tempfile

path = Path(sys.argv[1]).resolve()
data = path.read_bytes()
base = 0x400000
assert len(data) == (164 if path.parent.name == "shared" else 173), len(data)
assert data[:16] == b"\x7fELF\x02\x01\x01" + bytes(9)
assert struct.unpack_from("<HHIQQQI6H", data, 16) == (
    2, 62, 1, base+120, 64, 0, 0, 64, 56, 1, 0, 0, 0)
assert struct.unpack_from("<II6Q", data, 64) == (
    1, 5, 0, base, base, len(data), len(data), 2**21)
message = b"Hello, world!\n"
assert data.endswith(message)
assert data[120:-14].count(b"\x0f\x05") == (1 if path.parent.name == "shared" else 2)
assert struct.pack("<I", base+len(data)-len(message)) in data[120:-14]
if len(sys.argv) > 2:
    with tempfile.TemporaryDirectory() as tmp:
        assert subprocess.check_output([path], cwd=tmp, timeout=1) == message
        with open("/dev/full", "wb") as stream:
            assert subprocess.run([path], stdout=stream, cwd=tmp, timeout=1).returncode == 0
    print(path, len(data), "bytes passed")
