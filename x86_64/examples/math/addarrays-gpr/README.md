# gpr array addition

Add 64-bit integers modulo 2^64 with general registers. Requires AMD64. The [kernel](../../../lib/math/addarrays/gpr_addarrays.s)
accepts destination, left and right pointers in SysV order and a size_t count in RCX.
Either input may be the output. Avoid partially overlapping ranges.
A zero count touches no elements.

The tui/math/addarrays/gpr and staging versions use the same arithmetic.
The [driver](../arrays.inc) preserves the sample values and printf layout,
promotes floating arguments to double and flushes before the exit syscall.
The link uses GNU as and ld with libc for formatted output.

Run `make check` for static inspection. On a suitable CPU, `make test-all`
compares release and DWARF output, checks failed output and tests the
routine with guards and aliases. Run `build/release/addarrays-gpr` after `make`.
