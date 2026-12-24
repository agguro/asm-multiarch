# IPv4 to hexadecimal

Use `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/ip2hex 192.0.2.1` to print C0000201
and 010200C0 on separate lines. Each line contains eight uppercase
digits. The first is the numeric address with the first octet high.
The second is the integer whose little-endian bytes are in network order.
Invalid input prints the original usage message and exits 0. Failed
writes return 1. No DNS, sockets or interfaces are involved.

The tui/basics/networking/ip2hex example and GNU-as staging use SCASB,
LODSB and shift-and-add decimal conversion. The [extracted routines](../../../lib/networking/README.md)
bound the delimiter scans, leave argv intact, initialize the accumulator
and keep the paired htond and ntohd labels. Rotating a dword four bits
at a time and masking each nibble preserves the original formatting lesson.
The program sends both lines through write_span.

Linux RISC-V 64 PIE, GNU as and ld, no CRT. `make test-all` builds listings
and checks stripped release and DWARF output, invalid groups and /dev/full.
Use `make clean` to remove builds.
Both builds passed the [x86 checks](../../../../x86_64/examples/networking/ip2hex/README.md) under QEMU.
