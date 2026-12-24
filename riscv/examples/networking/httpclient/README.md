# HTTP test client with a heap buffer

Run `make`, then `timeout 5 qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/verbose/httpclient 4444` with
a disposable loopback listener. The argument selects the port on 127.0.0.1.
This sends the historical LF-delimited index.php request and streams the
reply to stdout. CONFIG=quiet omits both connection messages.

The archive sockettest and subtree HTTP/httpclient share the same 4096-byte
brk buffer and optional DEBUG messages. The basics sockettest is a
different program. The review and staging forms pass the address after
timeval as the setsockopt length. Here SO_RCVTIMEO takes its actual
16-byte size. A one-second idle receive exits with an error. The heap is
restored after EOF. See [local.s](../../../lib/networking/README.md).

`make variants` exercises both message settings and both build modes
against temporary listeners. Tests check the exact request, binary data
around 4096 bytes, EOF, real receive timeout and refusal.
All four QEMU selections passed the [x86 fixtures](../../../../x86_64/examples/networking/httpclient/README.md) using make test-all.
