# Quadword bit operations

Linux SysV AMD64, no memory operands or external dependencies. See source
headers for volatile scratch registers. These functions do not dispatch
at runtime; check POPCNT support before calling the two counters.

| Source and symbol | Input | RAX |
|---|---|---|
| [nlz](nlz.s) | RDI quadword | leading zero count, 64 for zero |
| [popcount](popcount.s) | RDI quadword; RSI zero selects clear bits, nonzero set bits | population selected, 0..64 |
| [srol, sror](signed_rotate.s) | RDI value, RSI signed width, RDX unsigned count | left or right rotation of low width-1 bits |

Rotations need no extensions. Widths outside 2..64 leave the input
unchanged. For valid widths the sign and all higher bits stay fixed;
the count is reduced modulo the body width. Thus srol(0xAB85,8,1) gives
0xAB8A. The original discarded bits above the sign on nonzero rotations
but preserved them for zero; the repaired API is consistent for both.

Staging only annotated the three 9ed3809f0 sources. Kept bit fill and
inverted population for nlz, the conditional inversion mask for popcount,
and constant-work block shifts with division for signed rotations.
The two entry symbols now have separate sizes and a private tail target.

Use make for the archive and normal/debug shared objects; make check for
style and ELF inspection, make smoke for selected cases and make test for
both builds. Native tests passed 2,180 leading-zero queries, 6,540 bit
queries and 38,592 rotations per build against text-based oracles.
Use make disasm, make size and make clean for inspection and cleanup.

## Byte shuffle demonstrations

All three use RDI for a writable array and RSI for its byte count. They
modify only the supplied range, with no return value and no memory access
for lengths below two. See the source contracts for clobbers. No libraries.

- [fisher_yates_shuffle](fisher_yates_shuffle.s) chooses j in 0..i.
- [sattolo_shuffle](sattolo_shuffle.s) chooses j in 0..i-1, creating a
  single cycle on positions for n > 1.
- [merge_shuffle](merge_shuffle.s) recursively permutes each half and
  conditionally swaps items with the midpoint using O(log n) stack.

The 9ed3809f0 subtree and staging implementations differ only by port
comments. These keep their RDTSC sampling (user-mode access required).
Clock samples are correlated and modulo reduction can be biased. This
demonstrates index ranges and data movement, not uniform randomness.

Use make shuffle-check or make shuffle-test for just these routines.
The latter checks normal and DWARF shared objects plus an isolated
TEST_TICK=985 build against an exact Python model. Native tests passed
261 checks per function per build, including guard bytes, zero length,
repeated values, odd splits, sizes through 4,096 and the single-cycle
invariant with distinct bytes. The deterministic object is test-only.

## Josephus helpers

[rotateLeft](josephus.s) calls [nlz_bisect](nlz_bisect.s). These baseline
AMD64 routines use RDI for the input and RAX for the result. See their
headers and the [debugger example](../../examples/algorithms/josephus/README.md)
for clobbers, unsigned boundary behavior and the dedicated test-all harness.

## Archive XOR shifts

[xorshift_step](xorshift_step.s) takes RDI and returns RAX, applying
left 13, right 17, left 5 to 64-bit state, not 32-bit intermediates.
Zero maps to zero. This deterministic teaching routine does not provide
unique values or secure randomness. Run `make test` for 2,180 fixed
and seeded comparisons per normal and DWARF build.
