"""Match the x86_64 aligned fixture and include every surrounding byte."""
import random
import struct
import subprocess
import sys
import tempfile

rng = random.Random(123)
expected = bytearray()
with tempfile.TemporaryFile() as f:
    for dest in range(3):
        for _ in range(100):
            record = bytearray([0xa5] * 256)
            record[0] = dest
            for offset in (32, 96, 160):
                struct.pack_into("<8f", record, offset, *(rng.uniform(-1e4, 1e4) for _ in range(8)))
            f.write(record)
            a, b = (struct.unpack_from("<8f", record, offset) for offset in (32, 96))
            struct.pack_into("<8f", record, 32+64*dest, *(x+y for x, y in zip(a, b)))
            expected.extend(record)
    qemu, root, binary, variant = sys.argv[1:]
    for bits in ((0, 128, 256) if variant == "vector" else (0,)):
        f.seek(0)
        cpu = f"rv64,v=true,vlen={bits},vext_spec=v1.0" if bits else "rv64,v=false"
        run = subprocess.run([qemu, "-cpu", cpu, "-L", root, binary], stdin=f, env={},
                             capture_output=True, timeout=4)
        if variant == "vector" and not bits:
            assert run.returncode == 77 and not run.stdout
            continue
        assert run.returncode == 0 and run.stdout == expected and not run.stderr
        print(binary, cpu, "300 guarded additions with both aliases passed")
