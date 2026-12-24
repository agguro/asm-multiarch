# Verify transmitted parity

From `nasm-archive/examples/error-checking-correcting/checkparitybit.asm`
(updated 17 April 2021) and the [x86_64 versions](../../../../x86_64/examples/ecc/checkparitybit/README.md)
including the high-bit example from tui/basics/checkparity.

[checkparity.s](../../../lib/ecc/checkparity.s) uses scalar XOR folds
for the parity of each byte because RISC-V 64 has no PF. Under LP64D
a1 selects even (0) or odd (1) and a0 returns a match (1) or mismatch (0).

* checkparitybit and its alias checkparity reconstruct the low byte of
  a0 with parity at bit zero. Scratch registers are a2, a3 and t0.
  The default example checks 01101110 and 01101111 with both conventions.
  Even parity accepts 01101111 and 00111111 alike. Two changed bits can
  escape detection.
* checkparity63 saves bit 63 of a0 and folds the remaining data one byte
  at a time. It returns the expected bit in a1 as an additional assembly
  result and clobbers a2 through a4 and t0. The sample has two set
  data bits and received bit one. Even fails and odd passes.

Use cross binutils with `make`, then run
`qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/byte/checkparitybit`.
Use `make CONFIG=even` or `make CONFIG=odd` for the corresponding
release subdirectory and executable checkparity. Run `make variants` for
all six RV64GC PIE builds, all byte values, single-bit changes, output
and /dev/full (exit 1). Native `make callgrind` was not run.
