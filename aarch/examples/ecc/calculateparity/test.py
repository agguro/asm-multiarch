"""Exhaust every value in each of four lanes independently."""
from struct import pack
from verify import config, verify

word = 0x0123456789abcdef ^ ((config == "odd") << 63)
values = [i << shift for shift in range(0, 64, 16) for i in range(65536)]
values.extend((word, ~word & ((1 << 64)-1), (1 << 64)-1))
verify(f"{word:064b} has parity {config}.\n".encode(),
       b"".join(pack("<Q", n) for n in values),
       bytes(n.bit_count() & 1 for n in values))
