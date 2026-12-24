# avx2 array addition

Add 8 integers modulo 2^32 using V 1.0 at LMUL 2. Normal memory may be unaligned.

The [x86_64 example](../../../../x86_64/examples/math/addarrays-avx2/README.md)
supplies the sample and printed labels. The names identify the original
demonstration. The [RV64 kernel](../../../lib/math/addarrays/avx2_addarrays.s)
takes a0 destination, a1 left, a2 right.
Use disjoint arrays or exact output alias with either input.
The LP64D leaf returns no value and may change t0, v8–v15, vl and vtype.
The driver checks HWCAP V and exits 77 if unavailable.


Use GNU cross-binutils and target libc. Run `make` then
`qemu-riscv64 -cpu rv64,v=true,vlen=128,vext_spec=v1.0 -L /usr/riscv64-linux-gnu build/release/addarrays-avx2`.
`make test-all` checks release and DWARF ELF files, exact indexed output,
failed flush, malformed input and 36 guarded calls at VLEN 128 and 256 per build plus refusal without V.
