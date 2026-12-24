# Leading zeros and the Josephus problem

The [circle example](../../examples/algorithms/josephus/README.md)
links two RV64GC LP64D functions. Both take and return unsigned a0.
[nlz_bisect](nlz_bisect.s) tests successively smaller high halves
following Hacker’s Delight, second edition. Zero gives 64. It only
clobbers t0–t3. [rotateLeft](josephus.s) calls it and saves the high
bit in t1 in place of carry. Shifting the remaining bits back to scale
and inserting t1 produces the one-based survivor, zero for empty.
Caller-saved registers may change. Neither function signals errors.

Run `make` for math.a, math.so and an archive-linked probe.
`make test-all` checks both builds with the [cross tools](../../README.md).
QEMU user passed 677 sizes and all seven truncated final word lengths
per build, including unsigned boundaries and a deque oracle through 512.

## Scalar bit operations

These [x86_64 math library](../../../x86_64/lib/math/README.md)
counterparts use baseline RV64GC integer registers and no optional SIMD.

- [popcount](popcount.s) counts clear bits of a0 when a1 is zero and
  set bits otherwise. Conditional inversion precedes parallel sums in
  pairs, nibbles and bytes. A multiply collects the total in the high byte.
- [nlz](nlz.s) propagates the highest one down through successively
  doubled runs, then counts clear bits. Zero gives 64. The independent
  Josephus bisection above remains selectable.
- [srol and sror](signed_rotate.s) take value a0, signed field width a1
  and unsigned count a2. Rotate the low width minus one bits left or
  right, retaining the sign and every bit above it. Reduce the count
  modulo the body length. Widths outside 2–64 leave a0 unchanged.

Each result is returned in a0. `make test-all` checks both builds.
The archive-linked QEMU probe passed 3,696 records per build including
one-hot words, complements, invalid widths and maximum counts against
independent string rotations and Python bit counts.

[xorshift_step](xorshift_step.s) updates a0 with sequential XOR shifts
left 13, right 17 and left 5, discarding bits above bit 63. It keeps
no state between calls. The UUID formatting example
uses this transformation on counter samples. The bit probe compares
all 3,696 updates per build against masked Python arithmetic.

## Byte shuffles

The [x86_64 shuffles](../../../x86_64/lib/math/README.md) at the
subtree and staging baseline use timestamp samples. These RV64GC
ports use rdtime, requiring user access to the time CSR (Zicntr).
Timing correlations and modulo bias make them unsuitable for fair deals.
Use these routines to study index selection and data movement.

Pass a writable array in a0 and its byte count in a1. The routines
permute in place, have no return value and skip lengths below two.
[Fisher-Yates](fisher_yates_shuffle.s) chooses 0 through i, allowing a
self-swap. [Sattolo](sattolo_shuffle.s) chooses 0 through i minus one,
forming one cycle. Both shift the low counter word right by three.
[Merge](merge_shuffle.s) recurses on both halves, giving an odd extra
byte to the right, then swaps with the midpoint for odd samples.

`make shuffle-test` checks shuffle.a, shuffle.so and the separate
TEST_TICK=985 objects and test library. `make test-all` runs both modes.
QEMU probes passed a null zero-length call and 260 guarded records per
function per mode with live and fixed samples. They check permutations
through 4,096 bytes, Sattolo cycles for distinct inputs and exact fixed
results against the Python model. Use shuffle-check, shuffle-smoke,
shuffle-disasm or shuffle-size for individual targets.

[decimal128](decimal.s) retains Agguro’s variable-width
[four-limb division](../../../x86_64/examples/math/decimal.s) from the
2013 timed examples. Pass the low half in a0, high half in a1 and
a pointer past 39 writable bytes in a2. The LP64D leaf skips leading
zero limbs on each pass and writes digits backwards. Returns a byte
pointer in a0 and length in a1 without termination. Allow a0–a7 and
t0–t1 to change. Its 32 stack bytes hold four zero-extended limbs.
`make test-all` also runs an archive-linked probe against 1,014 guarded
values per mode, including UINT128_MAX, single bits and decimal boundaries.
