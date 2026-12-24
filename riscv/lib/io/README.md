# Linux descriptor I/O

The [x86 library](../../../x86_64/lib/io/README.md) retains the original
subtree and staging contracts with short-write handling. These RV64GC
LP64D entries accept a descriptor in a0 and a byte address in a1.

* [write_span](write_span.s) writes a2 bytes and returns the count in
  a0. Zero progress returns -EIO.
* [print_stringz](print_stringz.s) uses [scalar strlen](../strings/README.md)
  before a tail call to write_span. Omit the terminating zero.
* [read_exact](read_exact.s) fills a2 bytes and returns zero or one
  on early EOF. a1 and a2 then describe the unfilled suffix.

Errors return negative errno after a possible prefix. Use lengths through
SSIZE_MAX. Both span loops skip empty buffers and retry EINTR without
changing SIGPIPE policy. See source for clobbers.

With [cross tools](../../README.md), `make` builds io.a, io.so and a
PIE linked with the archive. `make test-all` checks both builds with
Python 3.10+ and QEMU user. Exact binary and text output, zero lengths,
invalid descriptors, a 4096-byte prefix before EAGAIN, early EOF and an
8192-byte multi-read record passed. The host must allow 4096-byte pipes.
No interruption or zero-progress error was injected.

[print](print.s) takes a0 pointer and a1 length, then tail-calls
write_span with stdout. See the [Automake greeting](../../examples/tui/hello-functions/README.md)
for release, debug and write-failure tests.

## Unsigned byte arrays

[print_uint8array](print_uint8array.s) follows the [x86_64 I/O
library](../../../x86_64/lib/io/README.md). Pass a0 descriptor, a1
readable bytes, a2 length and a3 items per line. Zero length permits
a null pointer. Each unsigned decimal field has minimum width two
and one trailing space. Nonzero wrap adds LF after each full or final
partial line. Return zero or negative errno after a possible prefix.
The routine uses u64toa and write_span, included in the library.

`make test-all` passed 90 length and wrap combinations per build,
including all byte values, disabled wrapping and UINT64_MAX wrap, plus
empty and invalid descriptor cases.

[write_string_bytes](write_string_bytes.s) accepts a descriptor in a0 and
a NUL-terminated string in a1. It calls write_span once per nonzero byte,
returning zero or the first negative errno. Earlier bytes may already
have been written. Allow volatile register changes. The archive variant
of [printenv](../../examples/tui/printenv/README.md) exercises the routine
under QEMU with synthetic environments and a read-only output descriptor.
