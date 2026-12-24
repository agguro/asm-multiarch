"""Check pthread partitions, timing, write failure, broadcast and tail guards."""
import os
from pathlib import Path
import re
import struct
import subprocess
import sys
import tempfile

binary, _, qemu, root = sys.argv[1:]
for path in (binary, Path(binary).with_name("probe")):
    assert subprocess.run([qemu, "-cpu", "rv64,v=false", "-L", root, path], input=b"", timeout=4).returncode == 77
for bits in (128, 256):
    run = [qemu, "-cpu", f"rv64,v=true,vlen={bits},vext_spec=v1.0", "-L", root]
    for path, cpus in [(Path(binary), os.sysconf("SC_NPROCESSORS_ONLN")),
                       (Path(binary).with_name("uneven"), 6)]:
        threads = min(128, max(1, cpus // 2))
        q, r = divmod(1000000, threads)
        out = subprocess.check_output(run + [path], text=True, timeout=8)
        clean, matches = re.subn(r"Execution Time: \d+\.\d{9} seconds\n", "", out)
        assert matches == 1 and clean == (
            f"CPUs detected: {cpus}. Spawning {threads} threads.\n"
            f"Workload: {q} per thread (Last: {q+r}). Total: 1000000 floats.\n"
            "Verification:\n  First element: 4.00\n  Last element:  4.00\n"
            "Multi-threaded RVV processing complete.\n"), out
        print(path, threads, "workers, remainder", r, "million sums passed")
    with open("/dev/full", "wb") as stream:
        assert subprocess.run(run + [binary], stdout=stream, timeout=8).returncode == 1

    expected = bytearray()
    with tempfile.TemporaryFile() as records:
        for n in range(34):
            for dest in range(3):
                buf = bytearray([0xa5])*1024
                buf[:2] = bytes([dest, n])
                floats = struct.Struct(f"<{n}f")
                floats.pack_into(buf, 356, *range(n))
                records.write(buf)
                floats.pack_into(buf, 36, *([-3.25]*n))
                floats.pack_into(buf, 36+320*dest, *(i-3.25 for i in range(n)))
                expected.extend(buf)
        records.seek(0)
        probe = Path(binary).with_name("probe")
        assert subprocess.check_output(run + [probe], stdin=records, timeout=4) == expected
    print("failed flush and 102 guarded broadcast/bridge calls passed")
