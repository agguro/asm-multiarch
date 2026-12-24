"""Compare complete guarded target records with byte-oriented ASCII operations."""
import struct
import subprocess
import sys
import tempfile

qemu, root, binary, choice = sys.argv[1:]
families = ("legacy", "gpr", "xmm", "ymm", "zmm")
if choice not in (*families, "branch", "all"):
    sys.exit("select legacy, branch, gpr, xmm, ymm, zmm or all")
methods = [(name, ref, family)
           for name, ref in [("toupper", bytes.upper), ("tolower", bytes.lower),
                             ("switchcase", bytes.swapcase)]
           for family in families]
methods.append(("switchcase", bytes.swapcase, "branch"))
lengths = [*range(130), 255, 256, 511]
count = len(lengths)*65
for index, (name, ref, family) in enumerate(methods):
    if choice not in ("all", family):
        continue
    expected = bytearray()
    with tempfile.TemporaryFile() as records:
        records.write(struct.pack("<QQ", index, count))
        for n in lengths:
            data = (bytes(range(1, 256))*3)[:n]
            for offset in [*range(64), 65536-65-n]:
                before = b"Z"*64
                after = b"\0" + (b"aZ"*32 if offset < 64 else b"")
                raw = before + data + after
                records.write(struct.pack("<QQ", offset, len(raw)))
                records.write(raw)
                expected.extend(before + ref(data) + after)
        records.seek(0)
        vector = family in ("xmm", "ymm", "zmm")
        for bits in ((0, 128, 256) if vector else (0,)):
            records.seek(0)
            cpu = f"rv64,v=true,vlen={bits},vext_spec=v1.0" if bits else "rv64,v=false"
            run = subprocess.run([qemu, "-cpu", cpu, "-L", root, binary], stdin=records,
                                 capture_output=True, timeout=10)
            if vector and not bits:
                assert run.returncode == 77 and not run.stdout
                continue
            assert run.returncode == 0 and not run.stderr, (name, family, run.returncode)
            assert run.stdout == expected, (name, family)
            print(name, family, bits, count, "guarded cases passed")
