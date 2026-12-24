# httpsocket loopback client

Build with `make` and run `timeout 5 build/release/httpsocket PORT`
against a disposable listener on 127.0.0.1. Have the listener close
after replying. The program prints connection messages around the exact
reply bytes using a 10240-byte static receive buffer.

This plain HTTP example retains the nested PHP path and all four trailing line feeds. TLS has a separate example.

The subtree and staging requests use LF line endings. These are historical
wire examples for local fixtures. The [shared loop](../../../include/networking/stream_client.inc)
checks transfers and reports errors. `make test-all` checks both build
modes against a temporary listener, including the complete request,
empty and binary responses, block boundaries and connection refusal.
`make MODE=debug callgrind` profiles one local exchange.
