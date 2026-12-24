# RFCOMM stream client

The subtree and staging source parse a fixed string into a channel-one
address and send hello! over a stream. The maintained example substitutes
a synthetic address and shares [the parser](../../../lib/bluetooth/README.md)
with the argument-driven sequenced-packet client.

Run `make variants` to test release and DWARF builds with a private Unix
stream at ./peer.sock. The test checks the ten-byte endpoint on stdout,
the six-byte payload, peer closure and a missing listener.
CONFIG=radio builds are inspected only. A radio check would require an
authorized isolated fixture with the matching synthetic address and a
channel-one listener. No live hardware was used.
