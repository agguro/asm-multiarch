# Quadword parity

From `nasm-archive/examples/error-checking-correcting/calculateparity.asm`
and [the x86_64 version](../../../../x86_64/examples/ecc/calculateparity/README.md).
The archive credits Hacker's Delight section 5.2, page 98.

[parity64 and parity](../../../lib/ecc/parity.s) share an LP64D entry.
Pass a quadword in a0. It clobbers t0 and returns zero for even population
or one for odd. Six XOR folds combine halves at distances 32 down to 1.
The display extracts bit 63 before each left shift, most
significant bit first. write_span failures exit 1.

Use GNU cross binutils and `make`, then
`qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/even/calculateparity`.
Expect 64 digits for 0x0123456789abcdef and “ has parity even.”
Use `make CONFIG=odd` and the odd directory to invert bit 63.
`make variants` checks both RV64GC PIEs in release and debug, ELF metadata,
exact output, /dev/full and all 65536 patterns per 16-bit lane plus three
whole-word cases. Native RISC-V 64 `make callgrind` was not run.
