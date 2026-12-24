"""Derive each parity equation from position numbers independently."""
from itertools import combinations
from struct import pack
from verify import verify

codes = []
for n in range(16):
    bits = [0] * 8
    for position, digit in zip((3, 5, 6, 7), f"{n:04b}"):
        bits[position] = int(digit)
    for check in (1, 2, 4):
        bits[check] = sum(bits[i] for i in range(1, 8) if i & check) % 2
    short = sum(bits[i] << (7-i) for i in range(1, 8))
    codes.append(short * 2 + short.bit_count() % 2)
for shift, distance in ((1, 3), (0, 4)):
    assert min(((a ^ b) >> shift).bit_count() for a, b in combinations(codes, 2)) == distance
expected = ("Hammingcode demo by Agguro - 2012\nDatabits       : 1011\n"
            f"Hamming(7,4)   : {codes[11] >> 1:07b}\nhamming(8,4)   : {codes[11]:08b}\n")
verify(expected.encode(), b"".join(pack("<Q", n) for n in range(256)), bytes(codes)*16)
