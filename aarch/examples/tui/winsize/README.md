# Terminal dimensions

Run `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/subtree/winsize`
with stdout on a terminal. Linux TIOCGWINSZ supplies rows, columns and
two pixel dimensions as unsigned halfwords. The default [x86_64
subtree approach](../../../../x86_64/examples/tui/winsize/README.md)
uses print_stringz and reciprocal multiplication in u64toa.

Use `make VARIANT=archive` for the fixed-width labels and backward
digit stores of nasm-archive/examples/basics/winsize.asm. AArch64 UDIV
operates on the zero-extended halfword. Testing the whole quotient
keeps 2560 intact even though 256 has a zero low byte. Pre-indexed byte
stores move backwards without a direction flag.

Both builds return 1 for failed ioctl, formatting or output. A pipe
produces no dimensions. `make variants` or `make test-all` checks both
release and DWARF versions using three private PTY fixtures including
0, 2560 and 65535 plus a pipe. These tests leave the caller’s terminal alone.
