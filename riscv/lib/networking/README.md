# IPv4 helpers

[local.s](local.s) ports the [x86 loopback routines](../../../x86_64/lib/networking/README.md).
No DNS or remote address selection is involved. Callers must bound
blocking operations. The helpers use LP64D volatile state.

| Entry | Input | Result in a0 |
|---|---|---|
| local_address | a0 terminated decimal port, a1 writable 16-byte sockaddr_in | Zero or −EINVAL with destination unchanged |
| local_connect | a0 terminated decimal port | Owned TCP descriptor or negative errno |
| send_request | a0 connected descriptor, a1 bytes, a2 length | Zero or negative errno, possibly after partial transfer |

Use at most five digits and ports 1024 through 65535 on 127.0.0.1.
The send loop handles short writes and EINTR and suppresses SIGPIPE.

Run `make -j4 test-all` to build local.a and local.so, inspect the
shared library and run the archive probe under QEMU. Both modes
passed eleven guarded address cases and a 2,048-byte synthetic
transfer including a zero-length call and EPIPE after write shutdown.

## IPv4 text and byte order

[ipv4.s](ipv4.s) follows [the x86 implementation](../../../x86_64/lib/networking/README.md).
ipv4_parse and IP2Hex take a terminated ASCII string in a0. Supply
four decimal groups of one to three digits in 0 through 255. The
parser scans through NUL or 16 bytes, leaving input unchanged. The
first octet is most significant in the zero-extended a0 result.
Malformed input returns signed −1, distinct from 0xffffffff.

ipv4_reverse, htond and ntohd reverse the low word of a0 using two low-half byte
swaps around a halfword rotation. These entries use a1 as scratch.
The parser may change a1–a7, t0 and t6. No sockets are involved.

The same Makefile builds ipv4.a and ipv4.so. Both QEMU archive
probes passed 1,054 cases including all octets at each position,
malformed groups, both address extremes and inverse reversal.
