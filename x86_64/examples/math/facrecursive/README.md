# Recursive factorial

Agguro's 2013 factorial program accepts one or two ASCII digits in the
range 0 through 20. Run `make` and `build/release/facrecursive/facrecursive 20`.
The first line reads `20!=2432902008176640000`. The next reports elapsed
CLOCK_REALTIME in seconds with nine fractional digits. The measurement
includes call overhead and varies between runs. Invalid arguments (including
an empty string) print usage to stdout and exit 0 as for a help request.
Clock errors, backwards time and failed writes return 1.

The archive, GNU-as review, staging and Math/Factorial/Recursive versions
share the recursion. The factorialrecursive sibling uses the name
`facrec` and starts its digits inside the buffer. Select that usage text
and executable with `make PROGRAM=facrec`. Each recursive call saves n on
the stack, returns 1 for zero and multiplies on the way back. The private
RAX input gives RDX:RAX output. Even 20! fits in a signed quadword.

The original deliberately reused a 128-bit printer. The shared
[decimal routine](../decimal.s) retains its variable-length division with
four zero-extended 32-bit limbs and reserves all 32 stack bytes. RDI points
past 39 writable bytes. RSI and RDX return the first digit and length.
[The driver](../recursive.inc) combines length checking with decimal parsing,
borrows a full second when necessary and drains stdout through write_span.

Linux AMD64 PIE with GNU as and ld, no CRT. Use `make variants` for both
names, listings, release and DWARF ELF checks and Python factorial, usage
and failed-write tests. `make probe` injects full-width values with GDB.
`make callgrind` profiles 12! with Valgrind. `make clean` removes local builds.
