# Communicate through a named pipe

These [Beej examples](http://beej.us/guide/bgipc/output/html/multipage/fifos.html)
follow the [x86_64 subtree and staging peers](../../../../x86_64/examples/ipc/fifo/README.md).
Use `make` for both Armv8-A PIEs. In a private empty test directory with
trusted peers, launch build/release/tick/tick and build/release/speak/speak
by absolute path with QEMU and the target sysroot. Either can start first.

The creator requests mode 0600 for fifo-buffer and removes it on ordinary
exit. Existing regular files and symlinks are rejected. Interruption can
leave the FIFO behind. The reader reports each read, including EOF.
A stream can combine writes. The writer strips line feeds, splits lines
into 300-byte chunks and stops at a blank line or EOF. Each peer divides
three times and suppresses leading zeros except the units digit.

`make test-all` passed release and DWARF under QEMU user in disposable
directories with both startup orders, one through three decimal digits,
exact capacity, blank input, an unterminated tail, cleanup and rejection
of regular files and symlinks. Use `make clean` to remove local builds.
