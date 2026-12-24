"""Feed fixed-width calls to the assembly probe, checking every output byte."""
from pathlib import Path
import random
import struct
import subprocess
import sys
import tempfile

qemu, root, binary = sys.argv[1:]
methods = [line.split()[1].rstrip(",") for line in Path("methods.inc").read_text().splitlines()
           if line.startswith("    entry ")]
legacy = {4: "nibble", 8: "byte", 16: "word", 32: "dword", 64: "qword"}


def check(name, cases):
    index = methods.index(name)
    mode = [line.split()[-1] for line in Path("methods.inc").read_text().splitlines()
            if line.startswith("    entry ")][index]
    vector = mode in ("SIMD_PAIR", "VECTOR")
    scalar = [qemu, "-cpu", "rv64,v=false", "-L", root, binary]
    expected = bytearray()
    with tempfile.TemporaryFile() as records:
        for i, (src, result, span) in enumerate(cases):
            offset = i % 32 + 1
            if isinstance(src, int):
                src = src.to_bytes(8, "little")
            assert len(src) <= 32 and len(span) <= 96
            records.write(struct.pack("<QQ32s", index, offset, src) + bytes(16) + b"!"*128)
            expected.extend(result.to_bytes(16, "little"))
            expected.extend(b"!"*offset + span + b"!"*(128-offset-len(span)))
        records.seek(0)
        if vector:
            assert subprocess.run(scalar, stdin=records, timeout=3, env={}).returncode == 77
            for bits in (128, 256):
                records.seek(0)
                run = [qemu, "-cpu", f"rv64,v=true,vlen={bits},vext_spec=v1.0", "-L", root, binary]
                data = subprocess.check_output(run, stdin=records, timeout=12, env={})
                assert data == expected, (name, bits)
        else:
            data = subprocess.check_output(scalar, stdin=records, timeout=12, env={})
    if data != expected:
        first = next((i for i, pair in enumerate(zip(data, expected)) if pair[0] != pair[1]),
                     min(len(data), len(expected)))
        raise AssertionError((name, first//144, first % 144))
    print(name, len(data)//144, "passed")


def bcd_ascii(width):
    digits = width//4
    rng = random.Random(256+width)
    limit = 10**digits
    samples = range(limit) if width <= 16 else [
        0, 1, limit-1, *(rng.randrange(limit) for _ in range(1024))]
    for n in samples:
        text = str(n).zfill(digits)
        if width <= 64:
            src = int(text, 16) | (rng.getrandbits(64-width) << width)
            yield src, int.from_bytes(text.encode(), "big"), b""
        else:
            yield bytes.fromhex(text), 0, (text[::2]+text[1::2]).encode()


for width, prefix in legacy.items():
    check(prefix+"bcd2ascii", bcd_ascii(width))
for width in (*legacy, 128, 256):
    check(f"bcd2ascii_uint{width}", bcd_ascii(width))


def packed_inputs(width):
    digits = width//4
    rng = random.Random(128+width)
    limit = 10**digits
    if width <= 16:
        samples = range(limit)
    else:
        samples = [0, 1, limit-1]
        samples += [10**i+k for i in range(1, digits) for k in (-1, 0, 1)]
        samples += [rng.randrange(limit) for _ in range(4096)]
        if width == 128:
            samples += [2**64+k for k in (-1, 0, 1)]
    for n in samples:
        packed = int(str(n), 16)
        src = (packed.to_bytes(16, "little") if width == 128 else
               packed | (rng.getrandbits(64-width) << width))
        yield src, n, b""


for width in (*legacy, 128):
    check(f"bcd2bin_uint{width}", packed_inputs(width))
check("bcd2bin_uint128_scalar", packed_inputs(128))

for width, prefix in legacy.items():
    check(prefix+"bcd2bin", packed_inputs(width))
check("nibblebcd2bin_adjust", ((n, n-3*(n >= 5), b"") for n in range(13)))


def integers(width):
    rng = random.Random(64+width)
    limit = 1 << width
    if width <= 16:
        samples = range(limit)
    else:
        samples = [0, 1, limit-1]
        samples += [10**i+k for i in range(1, len(str(limit))) for k in (-1, 0, 1)]
        samples += [rng.randrange(limit) for _ in range(4096)]
    for n in samples:
        yield n | (rng.getrandbits(64-width) << width), n


for width in legacy:
    suffix = "dword" if width == 32 else f"uint{width}"
    check("bin2bcdP_"+suffix, ((src, int(str(n), 16), b"") for src, n in integers(width)))


def unpacked(width):
    count = len(str((1 << width)-1))
    for src, n in integers(width):
        digits = bytes(map(int, str(n).zfill(count)[::-1]))
        yield (src, int.from_bytes(digits, "little") if width < 64 else 0,
               digits if width >= 32 else b"")


for width in legacy:
    check(f"bin2bcdU_uint{width}", unpacked(width))
check("bin2bcd_uint8_unpacked", unpacked(8))


def packed(width):
    for src, n in integers(width):
        yield src, int(str(n), 16), b""


for width in (4, 8, 16, 64):
    check(f"bin2bcd_uint{width}", packed(width))
check("bin2bcd_uint4.packed", packed(8))
check("bin2bcd_uint8.unpacked", unpacked(8))
check("bin2bcd_uint8_packed", packed(8))


def lanes(width):
    count = width//16
    layout = struct.Struct("<"+"H"*count)
    for start in range(0, 65536, count):
        values = [((start+i)*40503) % 65536 for i in range(count)]
        digits = layout.pack(*(n % 10 for n in values))
        if width == 128:
            yield layout.pack(*values), int.from_bytes(digits, "little"), b""
        else:
            yield layout.pack(*values), 0, digits


for width in (128, 256):
    for suffix in ("", "_table"):
        check(f"bin2bcd_uint{width}{suffix}", lanes(width))

for width, prefix in legacy.items():
    check(prefix+"bin2bcd.packed", packed(width))
    check(prefix+"bin2bcd.unpacked", ((src, result, span if width == 64 else b"")
                                     for src, result, span in unpacked(width)))


def interchange(encode):
    # Same values as x86_64/tests/conversion/x87_test.py.
    limit = 10**18 - 1
    rng = random.Random(87)
    values = [0, 1, -1, 654321, -654321, limit, -limit]
    values += [rng.randint(-limit, limit) for _ in range(4096)]
    for n in values:
        binary = n.to_bytes(8, "little", signed=True)
        decimal = bytes.fromhex(f"{abs(n):018d}")[::-1] + bytes([128 if n < 0 else 0])
        src, dst = (binary, decimal) if encode else (decimal, binary)
        yield b"!"+src, 0, dst
    if not encode:
        yield b"!"+bytes(9)+b"\x80", 0, bytes(8)


check("fpubcdtohex", interchange(False))
check("fpuhextobcd", interchange(True))


def hex_digits(width, order="big"):
    for src, n in integers(width):
        digits = f"{n:0{width//4}X}".encode()
        yield src, int.from_bytes(digits, order), b""


for width, prefix in legacy.items():
    check(prefix+"bin2hexascii", hex_digits(width))
for suffix in ("scalar", "volatile", "display"):
    check("qwordbin2hexascii_"+suffix, hex_digits(64, "little" if suffix == "display" else "big"))

for width in legacy:
    check(f"bin2hexascii_uint{width}", hex_digits(width, "big" if width == 8 else "little"))


def hex_vectors(width, planar):
    rng = random.Random(width)
    size = width//8
    inputs = [bytes((n+17*i) % 256 for i in range(size)) for n in range(256)]
    inputs += [rng.randbytes(size) for _ in range(1024)]
    for src in inputs:
        digits = src.hex().upper().encode()
        yield src, 0, digits[::2]+digits[1::2] if planar else digits


for width in (128, 256):
    check(f"bin2hex_uint{width}", hex_vectors(width, False))
    for suffix in ("", "_table"):
        check(f"bin2hexascii_uint{width}{suffix}", hex_vectors(width, True))
