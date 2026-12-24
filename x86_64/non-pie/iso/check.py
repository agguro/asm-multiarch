"""Check the El Torito pointer chain and both byte orders of the floppy extent."""
from pathlib import Path
import struct
import sys

iso, floppy = [Path(name).read_bytes() for name in sys.argv[1:]]
assert len(iso) == 743*2048
volume = iso[16*2048:17*2048]
assert volume[:7] == b"\1CD001\1"
assert volume[80:88] == struct.pack("<I", 743) + struct.pack(">I", 743)
assert int.from_bytes(volume[158:162], "little") == 21
assert int.from_bytes(iso[17*2048+71:17*2048+75], "little") == 22
entry = iso.index(b"BOOT.FLP;1", 21*2048, 22*2048) - 33
assert iso[entry+2:entry+18] == bytes.fromhex("17000000 00000017 00801600 00168000")
catalog = iso[22*2048:23*2048]
assert sum(struct.unpack("<16H", catalog[:32])) % 65536 == 0
assert catalog[30:44] == bytes.fromhex("55aa 8802 0000 0000 0100 17000000")
assert iso[23*2048:] == floppy
print(sys.argv[1], "floppy carrier passed")
