# L2CAP greeting

`make variants` runs release and DWARF tests over a private Unix
SOCK_SEQPACKET listener at ./peer.sock. The client takes exactly one
six-octet colon-separated argument. The fixture writes the packed
endpoint to stdout and sends hello! as one packet to the listener.
It checks mixed case, missing peers, bad lengths and invalid characters.

The subtree and staging source both describe PSM 0x1001 but store
0x0110. The maintained version stores 01 10 on little-endian AMD64,
includes address type and padding after the CID and rejects trailing
characters. [Address conversion](../../../lib/bluetooth/README.md)
preserves the original reverse-octet algorithm.

The same target builds and inspects CONFIG=radio without executing it.
A functional radio check requires an authorized isolated Bluetooth lab
with a disposable peer listening on PSM 0x1001. The expected result is
one six-byte greeting. No live hardware was used.
