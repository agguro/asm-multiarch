# VIES-style local POST

Run `make -j4 test-all`. A temporary loopback
listener checks the complete POST including the computed body length
and serves synthetic bytes. Tests cover invalid ports, refused connections,
empty replies, 1000-byte boundaries and multi-block reception.

For manual testing run `timeout 5 qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/viesvatchecker PORT` with
a disposable listener on 127.0.0.1 using an unprivileged port. The client
sends fixed XX and zero fields. The fixture should close after replying.
No public service or actual VAT identifier is used.

The archive, review and staged clients print connection messages and
stream all response bytes in 1000-byte blocks. This differs from the
GET examples' pipe and brk buffering. The maintained version keeps the
form fields, response path and framing, uses local headers, consistent
CRLF, a synthetic agent and an assembly-time two-digit body size.
The [stream loop](../../../include/networking/stream_client.inc) checks
short writes, interrupted receives and error returns.
Both builds passed the [x86 test cases](../../../../x86_64/examples/validation/viesvatchecker/README.md) under QEMU.
