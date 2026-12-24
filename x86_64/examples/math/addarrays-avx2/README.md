# avx2 array addition

Add eight unaligned 32-bit integers modulo 2^32. Requires AVX2. The [kernel](../../../lib/math/addarrays/avx2_addarrays.s)
accepts destination, left and right pointers in SysV order.
Either input may be the output. Avoid partially overlapping ranges.
The fixed width is 8 elements. No count is passed.

The tui/math/addarrays/avx2 and staging versions use the same arithmetic.
The [driver](../arrays.inc) preserves the sample values and printf layout,
promotes floating arguments to double and flushes before the exit syscall.
The link uses GNU as and ld with libc for formatted output.

Run `make check` for static inspection. On a suitable CPU, `make test-all`
compares release and DWARF output, checks failed output and tests the
routine with guards and aliases. Run `build/release/addarrays-avx2` after `make`.
