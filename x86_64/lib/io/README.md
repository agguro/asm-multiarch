# Linux descriptor output

AMD64 SysV, no CRT. Pass the file descriptor in EDI. All functions use
volatile registers as documented in the source and preserve callee-saved
registers. No buffer alignment needed. A negative RAX is a Linux errno,
not a negated byte count. A prefix can already have been written on error.

| Entry | Other inputs | Success | Dependencies |
|---|---|---|---|
| [write_span](write_span.s) | RSI readable bytes, RDX count through SSIZE_MAX | byte count | Linux write |
| [print_stringz](print_stringz.s) | RSI NUL-terminated string | length excluding NUL | [strlen](../strings/strlen.s), write_span |
| [print_uint8array](print_uint8array.s) | RSI bytes, RDX count, RCX items per line | zero | [u64toa](../conversion/u64toa.s), write_span |

The shared writer retries interrupted and positive short writes. It returns
-EIO on zero progress, propagates -EAGAIN without spinning and does not
change SIGPIPE handling. Empty spans succeed without a syscall. The array
format is minimum width two and a space after every item. Nonzero wrap adds
a newline after every full or final partial line. Zero wrap emits none.

The two original 9ed3809f0 subtree routines and their annotated staging
copies used unchecked writes. The array's signed comparison also padded
128..255. Padding now follows the returned decimal length; separators are
combined with each number in a stack-local span. Direct-object callers
must link write_span.o as well as the original dependencies.

Run make to assemble the archive and normal/debug shared objects. Shared
objects bind local functions so the Python process cannot substitute libc
strlen for this project's version. Use make check for style and ELF checks,
make smoke for short pipe tests, make test for both builds, make size,
make disasm and make clean. Native tests passed 98 cases per build using
anonymous pipes, including embedded NUL, unsigned extremes, zero count,
wrap boundaries, EBADF and a partial write followed by EAGAIN. EINTR and
the no-progress fallback were not injected.

## Two-argument stdout adapter

[print](print.s) takes a readable pointer in RDI and count in RSI and
tail calls write_span with stdout. Same return and error contract,
SysV volatile registers and flags clobbered. See the [separate-object
example](../../examples/tui/hello-functions/README.md) for native tests.

## Byte-at-a-time string output

[write_string_bytes](write_string_bytes.s) traverses the terminated string
in RSI with LODSB and calls write_span for each byte on descriptor EDI.
Returns zero or negative errno, clobbering SysV volatile registers and
flags. It preserves the educational byte loop used by archive variants
of arguments and printenv; both have make variants coverage.

## Exact-length input

[read_exact](read_exact.s) fills RDX bytes starting at RSI from descriptor
EDI. It retries interrupted reads. RAX returns zero for a complete record,
one on early EOF or a negative Linux error. RSI and RDX identify the
unfilled suffix. RCX, R11 and flags are also volatile. Caller owns the
descriptor. A zero-byte request succeeds without accessing it.
`make test` exercises both builds with guarded pipe records of 0 through
256 bytes and an invalid descriptor.
