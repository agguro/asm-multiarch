# Quadword parity

From `nasm-archive/examples/error-checking-correcting/calculateparity.asm`
and [the x86_64 version](../../../../x86_64/examples/ecc/calculateparity/README.md).
The archive credits Hacker's Delight section 5.2, page 98.

[parity64 and parity](../../../lib/ecc/parity.s) share an AAPCS64 entry.
Pass a quadword in x0. Only x0 changes, returning zero for even population
or one for odd. Six XOR folds combine halves at distances 32 down to 1.
The display shifts the original through carry with ADDS and ADC, most
significant bit first. write_span failures exit 1.

Use GNU cross binutils and `make`, then
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/even/calculateparity`.
Expect 64 digits for 0x0123456789abcdef and “ has parity even.”
Use `make CONFIG=odd` and the odd directory to invert bit 63.
`make variants` checks both Armv8-A PIEs in release and debug, ELF metadata,
exact output, /dev/full and all 65536 patterns per 16-bit lane plus three
whole-word cases. Native AArch64 `make callgrind` was not run.
