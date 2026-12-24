# Existing ACL connection timeout

The subtree [timeout source](../../../../x86_64/examples/tui/basics/bluetooth/set_flush_timeout/)
and [l2cap_server.asm](../../../../x86_64/examples/tui/basics/bluetooth/logical-link-control-and-adaptation-protocol/l2cap-server/)
are byte-identical. Both implement this utility. The
[x86_64 revision](../../../../x86_64/examples/bluetooth/set_flush_timeout/README.md)
corrects ioctl argument order and separates the controller fixture.

Use [the cross tools](../../../README.md) with `make` for the default
fixture. Run `make test` to supply a private Unix sequenced-packet peer.
The peer verifies the synthetic lookup, handle and historical timeout
of 4000, then supplies a command completion. Success prints
`Fixture accepted flush timeout.` The client checks length, opcode,
status and handle. Both modes passed six QEMU cases covering success,
truncation, failure status, wrong handle, EOF and short lookup.

`make variants` or `make test-all` also builds and inspects CONFIG=radio
in both modes. No radio execution took place. An authorized isolated
adapter with an existing ACL connection is required. The hardware build
takes one explicit address for hci0 and uses a timeout of 1600 units.
It calls [parse_bdaddr](../../../lib/bluetooth/README.md). Both builds
use [write_span](../../../lib/io/README.md). Use `make clean` for outputs.

[set_flush_timeout](main.s) takes six socket-order bytes at x0 and a
count of 625 microsecond units in w1. The hardware range is 0 through
2047. It changes the timeout for the existing link and returns 0 after
acknowledgement or a negative error in x0. Armv8-A AAPCS64, clobbers
x0–x8 and NZCV.
