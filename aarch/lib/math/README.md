# Leading zeros and Josephus

The two Armv8-A AAPCS64 routines follow the [maintained implementation](../../../x86_64/examples/algorithms/josephus/README.md)
and [archive](../../../nasm-archive/projects/Josephus-Problem/josephus_problem.asm).
Each takes an unsigned 64-bit x0 and returns x0.

* [nlz_bisect](nlz_bisect.s) halves the mask width from 32 to one bit
  and returns the leading zero count, including 64 for zero. This leaf
  clobbers x1–x4 and NZCV.
* [rotateLeft](josephus.s) returns the one-based survivor after removing
  every second position, or zero for an empty circle. It calls nlz_bisect
  and may clobber volatile registers and flags. ADDS captures carry and
  ADC inserts it after a flag-preserving rotation.

Use [the cross tools](../../README.md) with `make` for math.a and math.so
in build/release/default. The test PIE links math.a and write_span.
`make check` inspects ELF files. `make test-all` feeds the probe little-endian
words with Python 3.10 or later. Each QEMU user build passed 677 pairs
from circular elimination through 512 and boundaries up to UINT64_MAX.
Run `make clean` to remove build products.

[decimal128](decimal.s) retains Agguro’s variable-width
[four-limb division](../../../x86_64/examples/math/decimal.s) from the
2013 timed examples. Pass the low half in x0, high half in x1 and
a pointer past 39 writable bytes in x2. The AAPCS64 leaf skips leading
zero limbs on each pass and writes digits backwards. Returns a byte
pointer in x0 and length in x1 without termination. Allow x0–x9 and
flags to change. Its 32 stack bytes hold four zero-extended limbs.
`make test-all` also runs an archive-linked probe against 1,014 guarded
values per mode, including UINT128_MAX, single bits and decimal boundaries.

## Scalar bit operations

These [x86_64 math library](../../../x86_64/lib/math/README.md)
counterparts use baseline Armv8-A integer registers and no optional SIMD.

- [popcount](popcount.s) counts clear bits of x0 when x1 is zero and
  set bits otherwise. Conditional inversion precedes parallel sums in
  pairs, nibbles and bytes. A multiply collects the total in the high byte.
- [nlz](nlz.s) propagates the highest one down through successively
  doubled runs, then counts clear bits. Zero gives 64. The independent
  Josephus bisection above remains selectable.
- [srol and sror](signed_rotate.s) take value x0, signed field width x1
  and unsigned count x2. Rotate the low width minus one bits left or
  right, retaining the sign and every bit above it. Reduce the count
  modulo the body length. Widths outside 2–64 leave x0 unchanged.

Each result is returned in x0. `make test-all` checks both builds.
The archive-linked QEMU probe passed 3,696 records per build including
one-hot words, complements, invalid widths and maximum counts against
independent string rotations and Python bit counts.

## Byte shuffles

The [x86_64 shuffles](../../../x86_64/lib/math/README.md) at the
subtree and staging baseline use timestamp samples. These Armv8-A
ports use CNTVCT_EL0, requiring user access to the virtual counter.
Timing correlations and modulo bias make them unsuitable for fair deals.
Use these routines to study index selection and data movement.

Pass a writable array in x0 and its byte count in x1. The routines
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

[xorshift_step](xorshift_step.s) updates x0 with sequential XOR shifts
left 13, right 17 and left 5, discarding bits above bit 63. It keeps
no state between calls. The [formatting example](../../examples/tui/uuid/README.md)
uses this transformation on counter samples. The bit probe compares
all 3,696 updates per build against masked Python arithmetic.
