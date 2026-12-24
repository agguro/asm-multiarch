# gpr array addition

Add 64-bit integers modulo 2^64 with general registers.

The [x86_64 example](../../../../x86_64/examples/math/addarrays-gpr/README.md)
supplies the sample and printed labels. The names identify the original
demonstration. The [Arm kernel](../../../lib/math/addarrays/gpr_addarrays.s)
takes x0 destination, x1 left, x2 right and x3 element count (zero permitted).
Use disjoint arrays or exact output alias with either input.
The AAPCS64 leaf returns no value and may change x0–x5 and NZCV.
Only general registers are needed for addition.


Use GNU cross-binutils and target libc. Run `make` then
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/addarrays-gpr`.
`make test-all` checks release and DWARF ELF files, exact indexed output,
failed flush, malformed input and 144 guarded calls per build.
