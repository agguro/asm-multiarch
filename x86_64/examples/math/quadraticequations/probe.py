"""Check the fraction object's standalone output modes in a stopped CGI."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1])
with tempfile.NamedTemporaryFile(dir=binary.parent) as data:
    for mode, value, expected in [(-1, 6, "3/2"), (-2, 6, "+3/2"), (-1, -6, "-3/2")]:
        body = f"d={value}&x1=4&x2=0".encode()
        data.seek(0)
        data.write(body)
        data.truncate()
        data.flush()
        commands = ["set environment REQUEST_METHOD POST",
                    f"set environment CONTENT_LENGTH {len(body)}",
                    "break *fraction_write", f"run < {data.name}", "set $begin=$rdi",
                    f"set $ebx={mode}", "finish", 'printf "text=%s\\n", (char*)$begin']
        probe = subprocess.run(["gdb", "-nx", "-q", "-batch",
                                *(part for cmd in commands for part in ("-ex", cmd)),
                                "--args", binary], capture_output=True, timeout=8, text=True)
        assert probe.returncode == 0 and f"text={expected}\n" in probe.stdout, probe
print("Standalone fraction signs and simplification passed")
