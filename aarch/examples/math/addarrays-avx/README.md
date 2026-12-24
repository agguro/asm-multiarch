# avx array addition

Add 8 binary32 values using 2 NEON registers per input. Normal memory may be unaligned.

The [x86_64 example](../../../../x86_64/examples/math/addarrays-avx/README.md)
supplies the sample and printed labels. The names identify the original
demonstration. The [Arm kernel](../../../lib/math/addarrays/avx_addarrays.s)
takes x0 destination, x1 left, x2 right.
Use disjoint arrays or exact output alias with either input.
The AAPCS64 leaf returns no value and may change v0–v3 and FPSR.
The driver checks HWCAP_FP and HWCAP_ASIMD and exits 77 if unavailable.


Use GNU cross-binutils and target libc. Run `make` then
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/addarrays-avx`.
`make test-all` checks release and DWARF ELF files, exact indexed output,
failed flush, malformed input and 36 guarded calls per build.
