"""Check both parity conventions and the extended Hamming equations."""
import ctypes as c
import sys

lib = c.CDLL(sys.argv[1])
lib.parity64.argtypes = [c.c_uint64]
lib.checkparity63.argtypes = [c.c_uint64, c.c_uint]
for n in range(256):
    for odd in range(2):
        expected = n.bit_count() % 2 == odd
        assert lib.checkparitybit(n, odd) == lib.checkparity(n, odd) == expected
        for shift in range(0, 64, 8):
            assert lib.parity64(n << shift) == n.bit_count() % 2
            assert lib.checkparity63(n << shift, odd) == expected
    code = lib.hamming84(n)
    assert 0 <= code <= 255 and code.bit_count() % 2 == 0
    assert (code >> 5 & 1)*8 + (code >> 1 & 7) == n & 15
    for bit in (1, 2, 4):
        assert sum(code >> (8-i) & 1 for i in range(1, 8) if i & bit) % 2 == 0
print(sys.argv[1], "all byte inputs, eight parity positions and Hamming equations passed")
