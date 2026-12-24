# Quadword parity

Run `make` and `build/release/calculateparity`. The original quadword
0x0123456789ABCDEF has 32 set bits, so the 64 binary digits are followed
by “ has parity even.”. Use `make CONFIG=odd` to toggle the top bit.
Failed writes exit 1.

The archive cites *Hacker's Delight*, section 5.2, page 98. Both subtree
copies, the review and staging use the same shift-and-XOR fold.
[parity.s](../../../lib/ecc/parity.s) takes the quadword in RAX at
`parity` or RDI at the SysV `parity64` entry. It returns 0 for even
or 1 for odd in RAX and clobbers RCX, RDX and flags. The six shifts
combine halves until the low bit represents the whole word.
RCL and ADC emit the original word most significant bit first into a
zeroed line buffer. write_span drains it in one call.

Linux AMD64 PIE with GNU binutils, listings and no CRT. `make variants`
checks release and DWARF ELF metadata, both messages, /dev/full and
all 65536 values in each of four 16-bit lanes via Python ctypes.
`make callgrind` profiles the example. `make clean` removes local builds.
