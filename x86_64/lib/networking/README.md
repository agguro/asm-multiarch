# IPv4 text and byte order

`make` builds ipv4.a and ipv4.so in build/release using GNU binutils.
The PIC module needs no other objects. Use `make debug` for DWARF,
`make check` to inspect exports and ELF metadata, `make test-all` to
test both configurations with Python ctypes and `make clean` to remove them.

| SysV symbol | Original entry | Result |
| --- | --- | --- |
| ipv4_parse (RDI) | IP2Hex (RSI) | RAX contains the zero-extended dword or signed −1 |
| ipv4_reverse (EDI) | htond and ntohd (EAX) | EAX contains the byte-reversed dword |

Pass a readable NUL-terminated ASCII string of four decimal groups,
each one to three digits in 0..255. The leftmost group supplies the
most significant byte. The routine reads through the terminator or
16 bytes, whichever comes first. The terminator stays intact.
0xffffffff is valid and distinct from the 64-bit error value.
Parsing uses caller-saved registers and clears DF. Reversal uses
three rotates, changes flags and preserves all registers except RAX.

The [ip2hex program](../../examples/networking/ip2hex/README.md) calls
the historical register entries. Neither routine uses the network.

## Local socket helpers

[local.s](local.s) is linked directly by the VAT clients. These SysV
routines may change volatile registers and flags. No DNS is used.

* local_address takes a NUL-terminated port in RDI and a 16-byte destination
  in RSI. It returns zero with a loopback sockaddr_in, or -EINVAL for a
  nondecimal port, more than five digits or values outside 1024..65535.
* local_connect takes that same string in RDI and returns a connected
  descriptor owned by the caller or a negative Linux error in RAX.
* send_request takes the socket in EDI, span in RSI and length in RDX.
  It retries interrupted and partial sends with MSG_NOSIGNAL. RAX returns
  zero or a negative error. A prefix may already have reached the peer.

Run `make -C ../../examples/validation/vatchecker test-all` to exercise
these routines together against an isolated TCP listener.

The local Makefile also builds local.a and local.so separately. Run
`make -f local.mk MODE=debug test` to check just this module. The test verifies
port boundaries, guard bytes, a binary loopback transfer and EPIPE after
a local write shutdown. The default `test-all` covers both libraries.
