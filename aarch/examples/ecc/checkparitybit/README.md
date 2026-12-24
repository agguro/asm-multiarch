# Verify transmitted parity

From `nasm-archive/examples/error-checking-correcting/checkparitybit.asm`
(updated 17 April 2021) and the [x86_64 versions](../../../../x86_64/examples/ecc/checkparitybit/README.md)
including the high-bit example from tui/basics/checkparity.

[checkparity.s](../../../lib/ecc/checkparity.s) uses scalar XOR folds
for the parity of each byte because AArch64 has no PF. Under AAPCS64
w1 selects even (0) or odd (1) and w0 returns a match (1) or mismatch (0).

* checkparitybit and its alias checkparity reconstruct the low byte of
  w0 with parity at bit zero. Scratch registers are w2, w3 and NZCV.
  The default example checks 01101110 and 01101111 with both conventions.
  Even parity accepts 01101111 and 00111111 alike. Two changed bits can
  escape detection.
* checkparity63 saves bit 63 of x0 and folds the remaining data one byte
  at a time. It returns the expected bit in w1 as an additional assembly
  result and clobbers x2 through x4 and NZCV. The sample has two set
  data bits and received bit one. Even fails and odd passes.

Use cross binutils with `make`, then run
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/byte/checkparitybit`.
Use `make CONFIG=even` or `make CONFIG=odd` for the corresponding
release subdirectory and executable checkparity. Run `make variants` for
all six Armv8-A PIE builds, all byte values, single-bit changes, output
and /dev/full (exit 1). Native `make callgrind` was not run.
