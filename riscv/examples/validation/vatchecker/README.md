# Local VAT response capture

`make test-all` builds release and DWARF PIE clients and runs temporary
IPv4 loopback fixtures under QEMU.
For manual use run `timeout 5 qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/vatchecker PORT`
against a disposable listener on 127.0.0.1 (port 1024 through 65535)
that replies and closes. Only synthetic XX and zero identifiers are sent.
The command writes the full response including headers to stdout.
It performs no business lookup or interpretation.

The archive, review and staged implementations use GET /check/, recvfrom
in 100-byte blocks, a pipe, brk and REP MOVSB. They collect the whole
response in the pipe before reading, so long replies can stall. The
[shared implementation](../vat_get.inc) drains each block and bounds the
accumulated reply at 1 MiB. HTTP lines use CRLF and syscall flags use a3.
The test checks the request, exact binary output at block boundaries,
empty and maximum replies, overflow, invalid ports, refusal and failed
output. A local error exits 1. Public VAT services are outside the test.
Both builds passed the [x86 fixtures](../../../../x86_64/examples/validation/vatchecker/README.md) with pipe2 and a byte-copy loop.
