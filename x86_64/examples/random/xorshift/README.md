# Xorshift frequency table

Run `make` and `build/release/xorshift` on Linux AMD64 with user-mode
RDTSC. The first line holds 255 comma-separated digits from 1 to 9.
The nine following lines count each digit. This is a teaching example
of George Marsaglia's xorshift idea. It makes no statistical guarantees.

The archive, GNU-as review and staging and all three subtree copies use
the same 64-bit shifts (left 13, right 17, left 5). Each step XORs the
shifted word with its pre-shift value. Each draw uses a fresh timestamp.
The [report driver](../histogram.inc) preserves inclusive interval mapping
with a zero remainder mapped to the upper endpoint. Unsigned division
covers the full word. A byte holds even 255 identical draws. SHRD and
SHLD pack decimal characters before rotations emit them. One buffered
write via write_span replaces per-character syscalls. Errors exit 1.

GNU as and ld build a CRT-free PIE with listings. `make variants` checks
ELF structure, style, 255 draws, independently recounted frequencies
and failed writes in release and DWARF. It also checks all draws with
synthetic timestamps starting at 0xfedcba9876543210 (`CONFIG=fixture`).
`make callgrind` profiles the default run. `make clean` removes local builds.
