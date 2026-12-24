# One-connection RFCOMM server

The subtree and staging source bind channel 1, accept one peer, display
its address on stderr and bracket the first read of up to 1024 bytes
on stdout. [format_bdaddr](../../../lib/bluetooth/README.md) traverses
the six-byte address backwards with an uppercase hex table.

`make variants` tests release and DWARF Unix stream fixtures with an
occupied path, an empty peer, a greeting and binary data. To pair the
fixture builds, start the server in a private empty directory. After
ready, run the RFCOMM fixture client there. The server uses a synthetic
peer address and removes its own ./peer.sock after the exchange.

The CONFIG=radio binaries are statically checked only. Testing the
Bluetooth bind, accept and returned address requires an authorized
isolated channel-one lab peer. No live hardware was used.
