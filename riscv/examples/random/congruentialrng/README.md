# congruentialrng frequency table

George Marsaglia's algorithm from NASM examples/pseudo-random-generators
follows the [x86 implementation](../../../../x86_64/examples/random/congruentialrng/README.md).
A single counter reading initializes the 64-bit state. Each draw uses
the entire updated word (69069 × state + 362437) modulo 2^64.

Run `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/counter/congruentialrng`.
The default requires user access to the time CSR (Zicntr). CONFIG=fixture uses
synthetic timing starting at 0xfedcba9876543210. This is a teaching
example with no statistical or security guarantees.

The [driver](../histogram.inc) maps exact multiples of nine to nine,
counts 255 draws in byte counters and packs decimal digits with shifts
before rotating them into output order. A failed write exits one.
`make -j4 test-all` and `make variants` exercise both modes and seed
selections. QEMU checks passed for all nine counts and /dev/full,
with exact agreement on every synthetic draw.
