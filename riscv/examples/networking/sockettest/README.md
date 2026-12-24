# sockettest loopback client

Build with `make` and run `timeout 5 qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/sockettest PORT`
against a disposable listener on 127.0.0.1. Have the listener close
after replying. The program prints connection messages around the exact
reply bytes using a 1000-byte static receive buffer.

This is the basics hello.html request with a Keep-Alive header. The archive sockettest with the index.php request lives under httpclient.

The subtree and staging requests use LF line endings. These are historical
wire examples for local fixtures. The [shared loop](../../../include/networking/stream_client.inc)
checks transfers and reports errors. `make test-all` checks both build
modes against a temporary listener, including the complete request,
empty and binary responses, block boundaries and connection refusal.
Both QEMU builds passed the same fixtures as the [x86 implementation](../../../../x86_64/examples/networking/sockettest/README.md).
