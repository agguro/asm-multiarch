# Eight aligned binary32 sums

[AddArrays](addarrays.s) follows nasm-archive/examples/avx/avxAddArrays
and the [x86_64 library](../../../../x86_64/lib/math/addarrays/README.md).
The original credits an [AVX-512 introduction](https://www.physicsforums.com/insights/an-intro-to-avx-512-assembly-programming/).
Pass three 32-byte aligned pointers in a0 (destination), a1 and a2
(sources). Each spans eight floats. Exact aliasing with either source
is supported. Avoid partial overlap. No return value. The LP64D leaf
uses dynamic rounding and may set floating-point exception flags.

The default uses eight scalar FADD.S instructions. VARIANT=vector uses
V 1.0 with LMUL 2. Callers must check Linux HWCAP F and additionally
V for vector calls. The probe checks both at VLEN 128 and 256 and
returns 77 if a required capability is absent.

`make test-all` builds addarrays.a and addarrays.so and checks both
variants in release and DWARF. Each archive-linked QEMU probe passed
300 guarded calls including both aliases. The optional C++ consumer
retains its non-PIE link, release stripping and tab-separated output.
`make consumer-test` could not build it because riscv64-linux-gnu-g++
is missing. No C++ runtime test was run.

## Additional kernels

Each kernel takes destination a0, left a1 and right a2. Use disjoint
arrays or exact output alias with either input. See each linked driver
for its contract and guarded QEMU tests. The kernels.a and kernels.so
builds use the same sources.

- [gpr_addarrays](../../../examples/math/addarrays-gpr/README.md) — Add 64-bit integers modulo 2^64.
- [scalar_addarrays](../../../examples/math/addarrays-scalar/README.md) — Add binary32 elements directly with scalar FADD.S.
- [fpu_addarrays](../../../examples/math/addarrays-fpu/README.md) — Widen binary32 to binary64 before addition and narrow once on store.
- [sse_addarrays](../../../examples/math/addarrays-sse/README.md) — Add 4 binary32 values with V 1.0 at LMUL 1.
- [avx_addarrays](../../../examples/math/addarrays-avx/README.md) — Add 8 binary32 values with V 1.0 at LMUL 2.
- [avx2_addarrays](../../../examples/math/addarrays-avx2/README.md) — Add 8 integers modulo 2^32 with V 1.0 at LMUL 2.
- [avx512_addarrays](../../../examples/math/addarrays-avx512/README.md) — Add 16 binary32 values with V 1.0 at LMUL 4.
- [avx2_addarrays_float](../../../examples/math/addarrays-multithread/README.md)
  takes a count in a3. [generate_data](generate_data.s) takes destination
  a0, count a1 and fill value fa0. Both require V 1.0, use four-byte
  aligned floats, support zero count and handle tails with scalar code.
