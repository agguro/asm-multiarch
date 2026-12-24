# Single RFCOMM connection

The [subtree server](../../../../x86_64/examples/tui/basics/bluetooth/radio-frequency-communication/rfcomm-server/)
and staging conversion bind channel 1, accept one peer, display its
address on stderr and bracket the first read of up to 1,024 bytes.
This Armv8-A port follows the [maintained fixture](../../../../x86_64/examples/bluetooth/rfcomm_server/README.md)
and uses [format_bdaddr](../../../lib/bluetooth/README.md)
and [write_span](../../../lib/io/README.md).

With [the cross tools](../../../README.md), use `make` for the default
fixture. Run `make test` to launch it under QEMU in a temporary directory.
After printing ready, it accepts one Unix stream at ./peer.sock and
reports a synthetic address. A greeting produces `received [hello!]`.
Only run this fixture in a private directory. It unlinks its socket after
a successful bind and leaves an occupied path intact.

`make variants` or `make test-all` passed occupied path, EOF, greeting
and full binary payload cases in both modes. CONFIG=radio had ELF checks
only. A hardware test requires a separately authorized isolated lab and
a channel-one peer. No radio execution took place. Use `make clean` for
local products.
