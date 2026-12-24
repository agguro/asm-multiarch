# fpu array addition

Widen binary32 to binary64 before addition and narrow once on store. RV64 has no x87 stack or 80-bit format. This preserves the wider intermediate lesson without reproducing x87 exceptions.

The [x86_64 example](../../../../x86_64/examples/math/addarrays-fpu/README.md)
supplies the sample and printed labels. The names identify the original
demonstration. The [RV64 kernel](../../../lib/math/addarrays/fpu_addarrays.s)
takes a0 destination, a1 left, a2 right and a3 element count (zero permitted).
Use naturally aligned disjoint arrays or exact output alias with either input.
The LP64D leaf returns no value and may change a0–a3, ft0, ft1, fflags.
The driver checks Linux HWCAP F and D and exits 77 if unavailable.


Use GNU cross-binutils and target libc. Run `make` then
`qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/addarrays-fpu`.
`make test-all` checks release and DWARF ELF files, exact indexed output,
failed flush, malformed input and 144 guarded calls per build.
