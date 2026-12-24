# Congruential frequency table

Run `make` and `build/release/congruentialrng` on Linux AMD64 with
user-mode RDTSC. The program prints 255 digits from 1 to 9, separated
by commas, then nine counts. It exits 1 on output failure.

The archive credits George Marsaglia. The review, staging and
tui/basics versions agree on a single initial timestamp and the recurrence
`seed = (69069 * seed + 362437) mod 2^64`. MUL produces a double-width
product. Keeping the low half implements the modulus, including wrapping
the addition. The full updated state feeds the next draw. Only the displayed
sample is reduced to 1..9.

The [shared driver](../histogram.inc) maps exact multiples of nine to
nine, counts with bytes and packs decimal digits using SHRD and SHLD.
This is a teaching demonstration. No distribution or security guarantees
are implied.

GNU as and ld build a CRT-free PIE with listings. `make variants` checks
ELF metadata, style, live counts and failed writes for release and DWARF,
then compares every draw to a Python recurrence from the fixed seed
0xfedcba9876543210 (`CONFIG=fixture`). `make callgrind` profiles the
default configuration. `make clean` removes build products.
