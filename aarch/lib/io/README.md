# Linux descriptor input and output

These Armv8-A AAPCS64 routines follow the existing
[GNU-as module](../../../x86_64/lib/io/README.md). The baseline source
was x86_64/lib/io/print_stringz.s. Its staging copy linked strlen.
The maintained version adds retry and explicit error returns.

* [write_span](write_span.s) takes descriptor w0, bytes x1 and length x2
  up to SSIZE_MAX. A zero count skips the syscall. It retries EINTR and
  advances across short writes. Clobbers x0–x4, x8 and NZCV.
* [print_stringz](print_stringz.s) takes descriptor w0 and a NUL-terminated
  string at x1. It calls [scalar strlen](../strings/README.md), restores
  the stack and branches to write_span. Assume volatile registers and
  flags are clobbered.

Both return the full byte count in x0 or a negative Linux errno. A prefix
may already have been delivered on failure. SIGPIPE behavior is unchanged.

With the [cross tools](../../README.md), use `make` for io.a, io.so and
the archive-linked output_test in build/release/default. Use `make check`
for ELF inspection, `make test` to run with the Python pipe harness or
`make test-all` to include debug. Use `make clean` to remove local outputs.
Both modes passed under QEMU user with exact text and binary bytes, empty
outputs, bad descriptors and a 4,096-byte prefix followed by EAGAIN.
The host needs Linux pipes that can be resized to 4,096 bytes.

[read_exact](read_exact.s) ports the [pipe reader](../../../x86_64/lib/io/read_exact.s).
Pass a descriptor in w0, writable destination in x1 and length in x2.
A zero length skips the syscall. It retries interrupted reads and
accumulates short reads. It returns zero on success, one on early EOF
or negative errno on failure in x0. In each case x1 and x2 describe the
unfilled suffix. Clobbers x0–x3, x8 and flags. Both QEMU probes passed
empty and truncated input, an 8192-byte record through a 4096-byte pipe,
invalid descriptors and zero length. Python 3.10+ supplies pipesize.

[print](print.s) preserves the two-argument interface of the NASM
Automake greeting. Pass a byte pointer in x0 and length in x1.
It tail-calls write_span for stdout and returns the count or negative
errno. See [the cross-object tests](../../examples/tui/hello-functions/README.md).

[write_string_bytes](write_string_bytes.s) takes descriptor w0 and
a terminated string in x1. It issues one write_span per byte before
NUL, returning zero or negative errno. The [archive environment
example](../../examples/tui/printenv/README.md) tests both outcomes.

## Unsigned byte arrays

[print_uint8array](print_uint8array.s) follows the [x86_64 I/O
library](../../../x86_64/lib/io/README.md). Pass w0 descriptor, x1
readable bytes, x2 length and x3 items per line. Zero length permits
a null pointer. Each unsigned decimal field has minimum width two
and one trailing space. Nonzero wrap adds LF after each full or final
partial line. Return zero or negative errno after a possible prefix.
The routine uses u64toa and write_span, included in the library.

`make test-all` passed 90 length and wrap combinations per build,
including all byte values, disabled wrapping and UINT64_MAX wrap, plus
empty and invalid descriptor cases.
