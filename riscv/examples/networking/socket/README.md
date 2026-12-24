# socket loopback client

Build with `make` and run `timeout 5 qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/socket PORT`
against a disposable listener on 127.0.0.1. Have the listener close
after replying. The program prints connection messages around the exact
reply bytes using a 100-byte static receive buffer.

The historical request includes dummy cookies, the fixed Host string localhost:4444 and an unconventional form line inside the GET headers. The port argument controls the connection independently.

The subtree and staging requests use LF line endings. These are historical
wire examples for local fixtures. The [shared loop](../../../include/networking/stream_client.inc)
checks transfers and reports errors. `make test-all` checks both build
modes against a temporary listener, including the complete request,
empty and binary responses, block boundaries and connection refusal.
Both QEMU builds passed the same fixtures as the [x86 implementation](../../../../x86_64/examples/networking/socket/README.md).
