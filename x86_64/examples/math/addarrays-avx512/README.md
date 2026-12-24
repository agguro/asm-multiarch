# avx512 array addition

Add sixteen unaligned binary32 values with ZMM registers. Requires AVX-512F. The [kernel](../../../lib/math/addarrays/avx512_addarrays.s)
accepts destination, left and right pointers in SysV order.
Either input may be the output. Avoid partially overlapping ranges.
The fixed width is 16 elements. No count is passed.

The tui/math/addarrays/avx512 and staging versions use the same arithmetic.
The [driver](../arrays.inc) preserves the sample values and printf layout,
promotes floating arguments to double and flushes before the exit syscall.
The link uses GNU as and ld with libc for formatted output.

Run `make check` for static inspection. On a suitable CPU, `make test-all`
compares release and DWARF output, checks failed output and tests the
routine with guards and aliases. Run `build/release/addarrays-avx512` after `make`.

On hosts without AVX-512F, `make test-sde-all` runs the same checks
under Intel SDE SKX (override SDE for the local executable). Both modes
passed under emulation. The native test still requires AVX-512F.
