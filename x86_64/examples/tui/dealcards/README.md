# Dealing 52 cards

Build with GNU make and binutils on Linux AMD64. Live runs use RDTSC.
These timing-dependent shuffles illustrate algorithms. They give no
guarantee of uniformity or unpredictability.

```sh
make VARIANT=subtree
./build/release/subtree/live/dealcards
make VARIANT=archive
./build/release/archive/live/dealcards
make -j4 variants
```

The default subtree prints the ordered deck and three grids of four
rows of thirteen cards using [print_uint8array](../../../lib/io/README.md).
Each [shuffle](../../../lib/math/README.md) starts from the ordered deck.
Fisher-Yates permits self-swaps. Sattolo excludes them to produce one
cycle. The recursive merge demonstration conditionally swaps cards with
the midpoint after processing each half.

The archive prints a single line of two-digit cards, each followed by a
space. Despite the comment mentioning twenty decks, the NASM entry point
deals once. Timestamp bits 3 through 10 give a candidate modulo 52 with
zero mapped to 52. Scan the filled prefix, retry duplicates and insert at
the first zero. Some clocks may never supply all residues. To bound that
case, the program exits 1 after 1,048,576 unsuccessful or successful draws
combined if the deck is still incomplete. Output errors also exit 1.

## History and verification

The archive path follows `nasm-archive/examples/basics/dealcards.asm`
and `nasm-review/examples/basics/dealcards.s`. The Makefile builds DWARF
and the archive source also documents stripping. The subtree path follows
`x86_64/tui/basics/dealcards/dealcards.s` and
`x86_64_consolidated/tui/dealcards/dealcards.s`.

Use `MODE=debug` for DWARF or the default stripped release.
`TICKS=fixed` replaces timestamp reads with 73 in the subtree routines
and a repeated ascending sequence in the archive (52, 1, 2, …, 51 after
rejection). The output path uses fixed in place of live.
The variants target passed native Python 3 checks in all eight builds.
Fixed tests compare complete decks. Eight live trials per live build
check layout, permutations and the Sattolo cycle where applicable.
Each build also tests a failed write.
