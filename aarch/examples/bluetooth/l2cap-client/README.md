# L2CAP sequenced greeting

The [subtree client](../../../../x86_64/examples/tui/basics/bluetooth/logical-link-control-and-adaptation-protocol/l2cap-client/)
and staging copy described PSM 0x1001 but encoded 0x0110.
This port follows the [corrected endpoint](../../../../x86_64/examples/bluetooth/l2cap-client/README.md),
including CID, address type and padding. It requires exactly one address
argument and uses [parse_bdaddr](../../../lib/bluetooth/README.md)
and [write_span](../../../lib/io/README.md).

With the [Armv8-A tools](../../../README.md), use `make` for the default
fixture. Run `make test` in this directory to create a private Unix
sequenced-packet listener and invoke the fixture with synthetic input.
Expect a 14-byte endpoint on stdout and one six-byte hello! packet.
Missing listeners, malformed or extra arguments and mixed case are covered.

`make variants` or `make test-all` checks both builds and configurations.
Both fixture modes passed QEMU user tests. `make CONFIG=radio check`
inspects the Bluetooth build only. A radio test requires a separately
authorized isolated lab with a disposable PSM 0x1001 listener. No radio
binary was executed. Use `make clean` for local products.
