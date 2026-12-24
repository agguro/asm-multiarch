"""Check the real floppy and boot altered copies in guest memory."""
import ctypes as c
from pathlib import Path
import sys

build = Path("build")
boot, kernel, floppy = [(build / (name + ".bin")).read_bytes()
                        for name in ("boot", "kernel", "floppy")]
root = 19 * 512
assert len(boot) == 512 and boot[-2:] == b"\x55\xaa"
assert boot[11:28] == bytes.fromhex("0002 01 0100 02 e000 400b f0 0900 1200 0200")
assert len(floppy) == 1474560 and floppy[:512] == boot
assert floppy[512:5120] == floppy[5120:root] == bytes.fromhex("f0ffffff0f").ljust(4608, b"\0")
assert floppy[root:root+12] == b"KERNEL  BIN "
assert floppy[root+26:root+32] == b"\2\0" + len(kernel).to_bytes(4, "little")
assert floppy[33*512:34*512] == kernel.ljust(512, b"\0")
if sys.argv[1:] == ["--layout"]:
    print("BPB, signature, FAT copies, root and kernel passed")
    sys.exit()

lib = c.CDLL("libx86emu.so.3")
lib.x86emu_new.restype = c.c_void_p
bios = (build / "bios.bin").read_bytes()
welcome = b"Kernel example by Agguro - Version 1.0.0.0\n\r"
error = b"Floppy error! Press any key..."


def run(image, expected, drive=0, failures=0, extra=b""):
    cpu = c.c_void_p(lib.x86emu_new(7, 0))
    assert cpu

    def write(addr, data):
        for i, byte in enumerate(data):
            lib.x86emu_write_byte(cpu, addr+i, byte)

    def read(addr, n):
        return bytes(lib.x86emu_read_byte(cpu, addr+i) & 255 for i in range(n))

    try:
        write(0xffff0, bytes.fromhex("ea00060000"))
        write(0x600, bios)
        write(0x7c00, boot)
        write(0x30000, image[:40*512])
        write(0x4f2, bytes([drive, failures]))
        assert lib.x86emu_run(cpu, 0) == 0
        output = read(0x500, int.from_bytes(read(0x4f0, 2), "little"))
        assert output == expected, (output, read(0x4f0, 8))
        failed = int(expected != welcome)
        assert read(0x4f4, 4) == bytes([failed, failed, failures, bool(drive)])
        if not failed:
            assert read(0x20000, len(kernel)) == kernel
            assert read(0x20200, len(extra)) == extra
    finally:
        lib.x86emu_done(cpu)


run(floppy, welcome)
run(floppy, welcome, drive=1, failures=2)
run(floppy, error, failures=3)
disk = bytearray(floppy)
disk[root] = 0xe5
run(disk, b"KERNEL.BIN not found!")
disk[33*512-32:33*512] = floppy[root:root+32]
disk[515:518] = bytes.fromhex("04 f0 ff")  # 2 -> 4 -> 3 -> EOC
disk[518:520] = bytes.fromhex("03 00")
disk[34*512:36*512] = b"B"*512 + b"A"*512
run(disk, welcome, extra=b"A"*512 + b"B"*512)
for link in (0, 1, 2, 2849, 0xff7):
    disk[515:517] = link.to_bytes(2, "little")
    run(disk, error)
print("10 real-mode boots passed with simulated BIOS interrupts")
