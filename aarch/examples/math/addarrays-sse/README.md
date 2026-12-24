# sse array addition

Add 4 binary32 values using 1 NEON register per input. Keep all buffers 16-byte aligned.

The [x86_64 example](../../../../x86_64/examples/math/addarrays-sse/README.md)
supplies the sample and printed labels. The names identify the original
demonstration. The [Arm kernel](../../../lib/math/addarrays/sse_addarrays.s)
takes x0 destination, x1 left, x2 right.
Use disjoint arrays or exact output alias with either input.
The AAPCS64 leaf returns no value and may change v0–v1 and FPSR.
The driver checks HWCAP_FP and HWCAP_ASIMD and exits 77 if unavailable.


Use GNU cross-binutils and target libc. Run `make` then
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/addarrays-sse`.
`make test-all` checks release and DWARF ELF files, exact indexed output,
failed flush, malformed input and 36 guarded calls per build.
