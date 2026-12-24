# Eight aligned binary32 sums

[AddArrays](addarrays.s) follows nasm-archive/examples/avx/avxAddArrays
and the [x86_64 library](../../../../x86_64/lib/math/addarrays/README.md).
The original credits an [AVX-512 introduction](https://www.physicsforums.com/insights/an-intro-to-avx-512-assembly-programming/).
Pass three 32-byte aligned pointers in x0 (destination), x1 and x2
(sources). Each spans eight floats. Exact aliasing with either source
is supported. Avoid partial overlap. No return value. The AAPCS64 leaf
can change v0–v3 and FPSR and uses the caller’s FPCR.

The scalar default uses eight scalar additions. VARIANT=neon uses two
128-bit vectors per source to cover the original YMM width. There is
no x86 upper-lane cleanup on Arm. Callers need HWCAP_FP and for NEON
also HWCAP_ASIMD. The probe checks the Linux auxiliary vector first.

`make test-all` builds addarrays.a and addarrays.so and checks both
variants in release and DWARF. Each archive-linked QEMU probe passed
300 guarded calls including both aliases. The optional C++ consumer
retains its non-PIE link, release stripping and tab-separated output.
`make consumer-test` could not build it because aarch64-linux-gnu-g++
is missing. No C++ runtime test was run.

## Additional kernels

The separate kernels.a and kernels.so export the following AAPCS64
leaves. Pass destination in x0, left in x1, right in x2. Use disjoint
buffers or exact destination alias. Counted routines take size_t x3
and accept zero without memory access. No return value. Each linked
driver supplies its own guarded tests via `make test-all`.

- [gpr_addarrays](../../../examples/math/addarrays-gpr/README.md) — Add 64-bit integers modulo 2^64 with general registers.
- [scalar_addarrays](../../../examples/math/addarrays-scalar/README.md) — Add binary32 elements directly with scalar FADD. The caller controls rounding through FPCR.
- [fpu_addarrays](../../../examples/math/addarrays-fpu/README.md) — Widen binary32 to binary64 before addition and narrow once on store. Arm has no x87 stack or 80-bit format. This preserves the wider intermediate lesson without reproducing x87 exceptions.
- [sse_addarrays](../../../examples/math/addarrays-sse/README.md) — Add 4 binary32 values using 1 NEON register per input. Keep all buffers 16-byte aligned.
- [avx_addarrays](../../../examples/math/addarrays-avx/README.md) — Add 8 binary32 values using 2 NEON registers per input. Normal memory may be unaligned.
- [avx2_addarrays](../../../examples/math/addarrays-avx2/README.md) — Add 8 integers modulo 2^32 using 2 NEON registers per input. Normal memory may be unaligned.
- [avx512_addarrays](../../../examples/math/addarrays-avx512/README.md) — Add 16 binary32 values using 4 NEON registers per input. Normal memory may be unaligned.
- [avx2_addarrays_float](../../../examples/math/addarrays-multithread/README.md)
  adds counted binary32 slices with a scalar tail. Its companion
  [generate_data](generate_data.s) instead takes x0 output, x1 count
  and s0 fill value. Both require FP and ASIMD, allow unaligned normal
  memory and accept zero. Both process eight floats per vector iteration.
