# Flush timeout packet exercise

The subtree's l2cap-server/l2cap_server.asm and
set_flush_timeout/set_flush_timout.asm are byte-identical. Both and the
staging conversion implement the same timeout utility. No independent
L2CAP server algorithm appears in those files.

`make test-all` exercises both builds with ./controller.sock in a
temporary directory. The private sequenced-packet fixture receives the
synthetic address and ACL selector, returns the eight-byte lookup prefix
with a two-byte handle appended, and inspects the command for 4000 timeout
units. The client skips unrelated completions, checks the event length,
opcode, status and handle, and rejects truncated records and EOF.

## Separate controller build

`make variants` runs the fixture suite, then builds and inspects
`CONFIG=radio` in release and debug modes. Neither controller binary
was executed. No isolated authorized Bluetooth connection was available.
The radio target excludes automatic execution and takes no built-in
peer address from the archive. It expects one address for an existing
ACL connection on local hci0. Do not use it on a live network.

In radio.s the SysV routine set_flush_timeout takes a six-byte address
in socket order in RDI and a timeout in ESI. It returns zero on an
acknowledged completion or a negative error and preserves the callee-saved
registers. It passes HCIGETCONNINFO in RSI and the request pointer in RDX,
correcting the reversed archive arguments. The command-complete event
filter and receive deadline limit the reply path. The historical 4000
unit test value is retained in the fixture. The device build uses 1600
units (one second) within its 11-bit timeout field.
