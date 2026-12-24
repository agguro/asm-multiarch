# Fixed-width AVX addition

`make test-all` builds static and shared modules with direct binutils and
checks 300 aligned calls per mode. The CPU and operating system must support
AVX. The SysV function `void AddArrays(float *out, const float *a, const float *b)`
adds exactly eight binary32 values per input with the caller's MXCSR settings.
All pointers require 32-byte alignment. Both loads precede the store, so
`out` may equal either input. VZEROUPPER clears the upper lanes before return.

The archive avxAddArrays project adapts an [AVX-512 example](https://www.physicsforums.com/insights/an-intro-to-avx-512-assembly-programming/)
to one YMM vector. The review and staging versions retain the same interface.
The archive C++ demonstration survives as an optional consumer linked with
the static library. Its explicit non-PIE link preserves the historical build
option. Run `make consumer-test` and `make MODE=debug consumer-test` on AVX
hosts to compare the tab-separated sums from 2 through 16. The release
consumer is stripped. Use `make clean` to remove all local build products.

## Other addition kernels

kernels.a and kernels.so export nine independent routines. For addition,
RDI points to the destination and RSI and RDX to the two sources. Counted
variants take a size_t count in RCX. Use exact aliasing or disjoint
buffers. See the linked source headers for volatile registers and flags.

| Entry | Elements | Instruction requirements |
| --- | --- | --- |
| [gpr_addarrays](gpr_addarrays.s) | Counted 64-bit integers with wraparound | Baseline |
| [fpu_addarrays](fpu_addarrays.s) | Counted binary32 | One free x87 stack slot |
| [scalar_addarrays](scalar_addarrays.s) | Counted binary32 | AVX |
| [sse_addarrays](sse_addarrays.s) | Four binary32, 16-byte aligned | AVX |
| [avx_addarrays](avx_addarrays.s) | Eight binary32 | AVX |
| [avx2_addarrays](avx2_addarrays.s) | Eight 32-bit integers with wraparound | AVX2 |
| [avx512_addarrays](avx512_addarrays.s) | Sixteen binary32 | AVX-512F |
| [avx2_addarrays_float](avx2_addarrays_float.s) | Counted binary32, scalar tail | AVX |
| [generate_data](generate_data.s) | Fill RDI with RSI binary32 copies of XMM0 low float | AVX2 |

The native combined test needs AVX2. The
[AVX-512 driver](../../../examples/math/addarrays-avx512/README.md)
checks that kernel under Intel SDE. The threaded example supplies the
pthread bridge separately.
