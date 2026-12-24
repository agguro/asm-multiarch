# scalar array addition

Add binary32 elements one at a time with VADDSS. Requires AVX. The [kernel](../../../lib/math/addarrays/scalar_addarrays.s)
accepts destination, left and right pointers in SysV order and a size_t count in RCX.
Either input may be the output. Avoid partially overlapping ranges.
A zero count touches no elements.

The tui/math/addarrays/scalar and staging versions use the same arithmetic.
The [driver](../arrays.inc) preserves the sample values and printf layout,
promotes floating arguments to double and flushes before the exit syscall.
The link uses GNU as and ld with libc for formatted output.

Run `make check` for static inspection. On a suitable CPU, `make test-all`
compares release and DWARF output, checks failed output and tests the
routine with guards and aliases. Run `build/release/addarrays-scalar` after `make`.
