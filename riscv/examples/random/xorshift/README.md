# xorshift frequency table

George Marsaglia's algorithm from NASM examples/pseudo-random-generators
follows the [x86 implementation](../../../../x86_64/examples/random/xorshift/README.md).
Each draw starts with a fresh counter reading. The 64-bit steps XOR
the prior word with itself shifted left 13, right 17 and left 5.

Run `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/counter/xorshift`.
The default requires user access to the time CSR (Zicntr). CONFIG=fixture uses
synthetic timing starting at 0xfedcba9876543210. This is a teaching
example with no statistical or security guarantees.

The [driver](../histogram.inc) maps exact multiples of nine to nine,
counts 255 draws in byte counters and packs decimal digits with shifts
before rotating them into output order. A failed write exits one.
`make -j4 test-all` and `make variants` exercise both modes and seed
selections. QEMU checks passed for all nine counts and /dev/full,
with exact agreement on every synthetic draw.
