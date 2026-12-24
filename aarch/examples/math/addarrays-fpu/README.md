# fpu array addition

Widen binary32 to binary64 before addition and narrow once on store. Arm has no x87 stack or 80-bit format. This preserves the wider intermediate lesson without reproducing x87 exceptions.

The [x86_64 example](../../../../x86_64/examples/math/addarrays-fpu/README.md)
supplies the sample and printed labels. The names identify the original
demonstration. The [Arm kernel](../../../lib/math/addarrays/fpu_addarrays.s)
takes x0 destination, x1 left, x2 right and x3 element count (zero permitted).
Use disjoint arrays or exact output alias with either input.
The AAPCS64 leaf returns no value and may change x0–x3, v0, v1, FPSR and NZCV.
The driver checks HWCAP_FP and exits 77 if unavailable.


Use GNU cross-binutils and target libc. Run `make` then
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/addarrays-fpu`.
`make test-all` checks release and DWARF ELF files, exact indexed output,
failed flush, malformed input and 144 guarded calls per build.
