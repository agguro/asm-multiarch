# Deal a 52-card deck

Use `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/subtree/live/dealcards.stripped`.
Live samples require user access to the time CSR (Zicntr) and can be correlated
or biased. These examples demonstrate data movement and index selection.

The [subtree version](../../../../x86_64/examples/tui/dealcards/README.md)
prints an ordered grid and three [shuffled grids](../../../lib/math/README.md).
Each starts in order. Fisher-Yates permits self-swaps. Sattolo creates
one cycle. The recursive algorithm conditionally swaps with the midpoint.

`make VARIANT=archive` follows nasm-archive/examples/basics/dealcards.asm.
Its entry deals once despite the historical comment about twenty decks.
Bits 3–10 modulo 52 select a card with zero mapped to 52. Scan the
filled prefix for duplicates before storing at the first zero. An
incomplete deck after 1,048,576 draws or output failure exits 1.
Print a single line of two-digit cards with trailing spaces.

Use `TICKS=fixed` for constant sample 73 in the subtree and ascending
duplicate samples in the archive. `make variants` checks all eight
release and DWARF configurations under QEMU. Fixed decks must match
exactly. Eight trials per live build check layout and permutations,
including the Sattolo cycle for the subtree. Each tests failed output.
