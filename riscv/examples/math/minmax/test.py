from pathlib import Path
import struct
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1])
command = [sys.argv[2], "-L", sys.argv[3]]
run = subprocess.run([*command, binary], env={}, check=True, capture_output=True, timeout=2)
assert not run.stdout and not run.stderr
for values in [[56, 45, 36, 67, 76, 22, 89, 12, 29, 83], [], [-7], [-8, -8],
               [-32768, 0, 32767], [31, 5, -12, -1]]:
    for tail in (b"", b"\xff"):
        with tempfile.TemporaryFile() as data:
            data.write(struct.pack(f"<{len(values)}h", *values) + tail)
            data.seek(0)
            result = subprocess.run([*command, binary.with_name("probe")], stdin=data,
                                    capture_output=True, check=True, timeout=2, env={})
            assert not result.stderr
            assert struct.unpack("<ii", result.stdout) == (min(values, default=0), max(values, default=0))
print(binary, "silent exit and 12 signed scans passed")
