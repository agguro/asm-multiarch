# RFCOMM stream client

The [subtree client](../../../../x86_64/examples/tui/basics/bluetooth/radio-frequency-communication/rfcomm-client/)
and staging conversion use a fixed channel-one address. This Armv8-A port
uses the [maintained synthetic value](../../../../x86_64/examples/bluetooth/rfcomm_client/README.md)
and [address parser](../../../lib/bluetooth/README.md). It takes no arguments.

Use [the cross tools](../../../README.md) with `make` for the default
fixture. Run `make test` to start a private Unix stream listener and
launch the QEMU client there. Expect a ten-byte endpoint on stdout,
hello! on the stream and clean peer closure. Missing listeners fail.

`make variants` or `make test-all` exercises both fixture modes and
statically checks both CONFIG=radio builds. Both fixture modes passed.
No radio binary was run. A hardware test requires a separately authorized
isolated channel-one listener matching the synthetic address. Run
`make clean` to remove local products.
