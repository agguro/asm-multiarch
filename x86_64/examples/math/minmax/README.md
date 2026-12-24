# Signed minimum and maximum

This silent Linux AMD64 PIE scans the original ten signed 16-bit integers.
Use `make debug`, then `gdb build/debug/minmax`. Enter `break *result`,
`run`, `p/d (short)$ax` and `p/d (short)$bx` to see 12 and 89 before the
exit syscall overwrites EAX. The program writes nothing and exits 0.

The archive and Math/MinMax sources agree. This version retains the
GNU-as staging version's RIP-relative addressing. Shifting the byte length
right counts words. LODSW advances through the list with DF clear. The
first word seeds both bounds, so negative-only lists work. JG and JL
compare signed words. An empty list skips LOOP and keeps zero defaults.

GNU as and ld build the program without a runtime. `make test-all` checks
ELF metadata and style, runs both modes and uses Python and GDB to check
six lists including signed extremes. The test uses object offsets from
the PIE entry to locate breakpoints even in the stripped release build.
Only the inferior's memory changes. `make clean` removes local builds.
