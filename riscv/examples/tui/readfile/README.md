# Bytewise file reader

Use `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/subtree/readfile README.md`.
Supply one regular file. The program opens it read-only and copies a
byte per iteration up to the initial fstat size or earlier EOF. A
complete nonempty copy gets an extra LF even if it ended with LF.
An empty file produces nothing. Special files may block or have zero size.

The default [subtree version](../../../../x86_64/examples/tui/readfile/README.md)
rotates and masks errno nibbles. `make VARIANT=archive` selects the
carry chain in nasm-archive/examples/basics/readfile.asm, using t2 to
save each outgoing bit. Both write uppercase diagnostics to stdout. Exit status
is 0 for success, 1 for I/O failure and 2 for usage errors.

`make variants` checks both modes with two usage errors, absent, long
and looping paths, four synthetic byte fixtures including NUL and
4,352 bytes, and /dev/full output failure.
