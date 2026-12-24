"""Compare two guest ISA profiles and simulate missing capability data."""
from pathlib import Path
import subprocess
import sys

binary, variant, qemu, root = sys.argv[1:]
run = [qemu, "-L", root]
for target in [Path(binary), *Path(binary).parent.glob("cpuid.stripped")]:
    for cpu, code in (("rv64,v=false", "IMAFDC"), ("rv64,v=true,vext_spec=v1.0", "IMAFDCV")):
        actual = subprocess.check_output(run + ["-cpu", cpu, target, "arg"],
                                         env={"SAMPLE": "yes"}, timeout=3)
        assert actual == f"Linux reports RV64{code}\n".encode(), actual
missing = subprocess.run(run + [Path(binary).with_name("missing")],
                         capture_output=True, timeout=3)
assert missing.returncode == 1 and missing.stdout == b"CPU identification is unavailable\n"
with open("/dev/full", "wb") as stream:
    assert subprocess.run(run + [binary], stdout=stream, timeout=3).returncode == 1
print(binary, "V disabled and enabled, missing capability and failed output passed")
