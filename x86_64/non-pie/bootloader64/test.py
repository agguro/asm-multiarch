"""Check the mixed-mode sector and execute its two unprivileged components."""
import ctypes as c
from pathlib import Path
from struct import pack
import subprocess
import sys

boot = Path("build/boot.bin").read_bytes()
sym = {name: int(addr, 16) for addr, kind, name in
       (line.split() for line in subprocess.check_output(
           ["nm", "build/boot.o"], text=True).splitlines())}
assert len(boot) == 512 and boot[-2:] == b"\x55\xaa"
assert Path("build/floppy.bin").read_bytes() == boot.ljust(1474560, b"\0")
assert boot[:5] == pack("<BHH", 0xea, 0x7c00+sym["real"], 0)
assert boot[sym["gdt"]:sym["long_mode"]] == pack(
    "<QQQHI", 0, 0x20980000000000, 0x920000000000, 23, 0x7c00+sym["gdt"])
assert pack("<BHH", 0xea, 0x7c00+sym["long_mode"], 8) in boot[:sym["gdt"]]
if sys.argv[1:] == ["--layout"]:
    print("boot size, signature, floppy, far jumps and descriptors passed")
    sys.exit()

cells = subprocess.check_output(["build/probe"], timeout=2)
assert cells[::2] == b"Hello World!".ljust(2000) and cells[1::2] == b"\x1f"*2000
lib = c.CDLL("libx86emu.so.3")
lib.x86emu_new.restype = c.c_void_p
cpu = c.c_void_p(lib.x86emu_new(7, 0))
assert cpu
try:
    # Force CPUCheck success in a private copy and halt before port I/O.
    image = bytearray(boot)
    image[sym["cpu_check"]:sym["cpu_check"]+2] = b"\xf8\xc3"
    image[sym["transition"]] = 0xf4
    for addr, data in [(0xffff0, bytes.fromhex("ea0000c007")), (0x7c00, image),
                       (0x9000, b"\xa5"*16384)]:
        for i, byte in enumerate(data):
            lib.x86emu_write_byte(cpu, addr+i, byte)
    assert lib.x86emu_run(cpu, 0) == 0
    tables = bytes(lib.x86emu_read_byte(cpu, i) & 255 for i in range(0x9000, 0xd000))
    expected = b"".join(pack("<Q", addr+3).ljust(4096, b"\0")
                        for addr in [0xa000, 0xb000, 0xc000])
    expected += b"".join(pack("<Q", i*4096+3) for i in range(512))
    assert tables == expected
finally:
    lib.x86emu_done(cpu)
print("four guest page tables and all 2000 native screen cells passed")
