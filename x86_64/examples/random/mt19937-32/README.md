# Historical 32-bit Mersenne Twister

Agguro, 2013. The archive cites [Matsumoto and Nishimura's MT page](http://www.math.sci.hiroshima-u.ac.jp/~m-mat/MT/emt.html).
Run `make` and `build/release/string-clock/mt19937-32` on Linux AMD64.
Output is about 13 MB. After two heading lines come one million numbers,
ten per row in 12-character fields, then a blank line and timing.
The program stores the numbers before printing. Only generation and storage
are timed using CLOCK_REALTIME. Output or clock failure exits 1.

## What the archive computes

Both archive copies (projects/mersenne-twister and examples/pseudo-random-generators),
the two subtree copies and their GNU-as counterparts agree on the following
details. The seed takes the low 32 bits of seconds times nanoseconds.
Initialize accepts that seed in EDI and expands 624 dwords using
1812433253. GenerateNumbers twists the array in place with offset 397.
Initialization twists once and extraction at index zero twists again.
Every updated state word and every tempered result is masked to 31 bits.
These historical choices produce a different sequence from standard MT19937.
ExtractNumber returns EAX and advances the shared index. This single-instance
example is for studying the implementation.

## Build and verify

GNU as and ld build a CRT-free PIE. `FORMAT=string` keeps the archive's
backwards STD/STOSB decimal conversion and restores DF before returning.
`FORMAT=manual` uses the subtree's explicit pointer decrement and zero case.
It returns the actual digit count in RDX, fixing the old register restore
that lost the length. Both use a row buffer and write_span. The
[shared timer](../../math/timed.inc) borrows a second across a nanosecond wrap.

`make variants` checks both formatters in release and DWARF with clock
seeds and `SEED=fixture` (5489). Python checks all million fields for width
and range or exact agreement with a separate recurrence, plus failed writes.
The original [numbers.txt](../../../../nasm-archive/projects/mersenne-twister/MT19937-32/numbers.txt)
has no recorded seed. Run `python3 test.py ../../../../nasm-archive/projects/mersenne-twister/MT19937-32/numbers.txt`
to check its structure and range. `make callgrind` profiles a full run.
`make clean` removes local builds.
