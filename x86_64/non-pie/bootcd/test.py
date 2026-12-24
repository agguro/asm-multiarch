"""Validate the CD contents, then boot copies in a disposable guest."""
import ctypes as c
from pathlib import Path
from struct import unpack
import sys

build = Path("build")
images = {}
for mode in ("shell", "pem1", "pem2", "pem3"):
    folder = build / mode
    images[mode] = iso = (folder / "cd.iso").read_bytes()
    assert len(iso) == 28*2048
    assert iso[32768:32775] == b"\1CD001\1"
    assert iso[32768+158:32768+166] == bytes.fromhex("15000000 00000015")
    assert iso[17*2048+71:17*2048+75] == (22).to_bytes(4, "little")
    cat = iso[22*2048:23*2048]
    assert cat == (folder / "catalog.bin").read_bytes()
    assert sum(unpack("<16H", cat[:32])) % 65536 == 0
    assert cat[30:44] == bytes.fromhex("55aa 8800 0000 0000 0400 17000000")
    files = {"BOOTCAT.BIN": folder / "catalog.bin", "BOOTLOAD.BIN": folder / "boot.bin",
             "KERNEL.BIN": folder / "kernel.bin"}
    for program in (["shell"] if mode == "shell" else ["pem1", "pem2", "pem3"]):
        files[program.upper()+".BIN"] = build / program / "payload.bin"
    pos = 21*2048 + 68
    while iso[pos]:
        record = iso[pos:pos+iso[pos]]
        assert len(record) >= 34
        name = record[33:33+record[32]].decode().removesuffix(";1")
        start = int.from_bytes(record[2:6], "little")*2048
        size = int.from_bytes(record[10:14], "little")
        assert record[2:6] == record[6:10][::-1] and record[10:14] == record[14:18][::-1]
        assert iso[start:start+size] == files.pop(name).read_bytes()
        pos += len(record)
    assert not files
if sys.argv[1:] == ["--layout"]:
    print("four CD layouts, boot catalogs and file extents passed")
    sys.exit()

lib = c.CDLL("libx86emu.so.3")
lib.x86emu_new.restype = c.c_void_p
bios = (build / "shell/bios.bin").read_bytes()
welcome = b"Mini Kernel example by Agguro - Version 1.0.0 Beta\n\r"


def run(image, expected, banks=b"", pixels=0, keys=0, resets=0, transfers=6):
    cpu = c.c_void_p(lib.x86emu_new(7, 0))
    assert cpu

    def read(addr, n):
        return bytes(lib.x86emu_read_byte(cpu, addr+i) & 255 for i in range(n))

    try:
        for addr, data in [(0xffff0, bytes.fromhex("ea00200000")), (0x2000, bios),
                           (0x50000, image), (0x7c00, image[23*2048:24*2048])]:
            for i, byte in enumerate(data):
                lib.x86emu_write_byte(cpu, addr+i, byte)
        result = lib.x86emu_run(cpu, 0)
        trace = read(0x4f0, 12)
        length, count, key, reset, reads, _, mode, writes = unpack("<HHBBBBHH", trace)
        output = read(0x500, length)
        assert result == 0 and output == expected, (result, trace, output)
        assert read(0x600, count) == banks and writes == pixels, (count, writes)
        assert (key, reset, reads, mode) == (keys, resets, transfers, 0 if resets else 0x107)
        if banks:
            assert read(0xa0000+78*256, 16640) == b"\4"*16640
    finally:
        lib.x86emu_done(cpu)


for name, image in images.items():
    shell = name == "shell"
    greeting = (b"shell" if shell else name.upper().encode()) + b" loading, please wait....\n\r"
    banks = bytes(range(0 if shell else 10, 79))+b"\0" if shell or name == "pem1" else b""
    run(image, greeting if shell else welcome+greeting+welcome,
        banks, (len(greeting)-2)*64 if shell else 0)
    print(name, "passed")
shell = images["shell"]
reboot = b"Press any key to reboot...\r\n"
run(shell.replace(b"KERNEL.BIN;1", b"OTHERX.BIN;1"), reboot, keys=1, resets=1, transfers=2)
run(shell.replace(b"SHELL.BIN;1", b"OTHER.BIN;1"),
    b"SHELL.BIN not found.\n\rpress any key to continue...\n\r", keys=1, transfers=5)
bad = bytearray(shell)
bad[21*2048] = 1
run(bad, reboot, keys=1, resets=1, transfers=2)
print("missing kernel, missing shell and malformed root passed")
