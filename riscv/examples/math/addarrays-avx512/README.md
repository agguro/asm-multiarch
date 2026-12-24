# avx512 array addition

Add 16 binary32 values using V 1.0 at LMUL 4. Normal memory may be unaligned.

The [x86_64 example](../../../../x86_64/examples/math/addarrays-avx512/README.md)
supplies the sample and printed labels. The names identify the original
demonstration. The [RV64 kernel](../../../lib/math/addarrays/avx512_addarrays.s)
takes a0 destination, a1 left, a2 right.
Use disjoint arrays or exact output alias with either input.
The LP64D leaf returns no value and may change t0, v8–v15, vl and vtype, and possibly fflags.
The driver checks Linux HWCAP F and D and HWCAP V and exits 77 if unavailable.


Use GNU cross-binutils and target libc. Run `make` then
`qemu-riscv64 -cpu rv64,v=true,vlen=128,vext_spec=v1.0 -L /usr/riscv64-linux-gnu build/release/addarrays-avx512`.
`make test-all` checks release and DWARF ELF files, exact indexed output,
failed flush, malformed input and 36 guarded calls at VLEN 128 and 256 per build plus refusal without V.
