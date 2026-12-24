# sse array addition

Add four 16-byte-aligned binary32 elements with VEX XMM instructions. Requires AVX. The [kernel](../../../lib/math/addarrays/sse_addarrays.s)
accepts destination, left and right pointers in SysV order.
Either input may be the output. Avoid partially overlapping ranges.
The fixed width is 4 elements. No count is passed.

The tui/math/addarrays/sse and staging versions use the same arithmetic.
The [driver](../arrays.inc) preserves the sample values and printf layout,
promotes floating arguments to double and flushes before the exit syscall.
The link uses GNU as and ld with libc for formatted output.

Run `make check` for static inspection. On a suitable CPU, `make test-all`
compares release and DWARF output, checks failed output and tests the
routine with guards and aliases. Run `build/release/addarrays-sse` after `make`.
