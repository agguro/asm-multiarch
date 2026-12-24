# gpr array addition

Add 64-bit integers modulo 2^64 with general registers.

The [x86_64 example](../../../../x86_64/examples/math/addarrays-gpr/README.md)
supplies the sample and printed labels. The names identify the original
demonstration. The [RV64 kernel](../../../lib/math/addarrays/gpr_addarrays.s)
takes a0 destination, a1 left, a2 right and a3 element count (zero permitted).
Use naturally aligned disjoint arrays or exact output alias with either input.
The LP64D leaf returns no value and may change a0–a5.
Only general registers are needed for addition.


Use GNU cross-binutils and target libc. Run `make` then
`qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/addarrays-gpr`.
`make test-all` checks release and DWARF ELF files, exact indexed output,
failed flush, malformed input and 144 guarded calls per build.
