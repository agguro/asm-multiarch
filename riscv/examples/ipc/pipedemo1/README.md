# pipedemo1 on RISC-V 64

Exchange three eight-byte records through one anonymous pipe.

This follows nasm-archive/examples/interprocess-communication/pipedemo1.asm.
Linux pipe2 with zero flags supplies both ends. One process writes three
greetings and closes the writer before reading. This works for 24 bytes.
Writing more than the pipe capacity could block before the first read.
[read_exact](../../../lib/io/README.md) handles short reads because
the pipe preserves no record boundaries. An actual newline byte follows
the receive area as in the improved subtree. Pipe errors go to stderr.
Tests reduce the descriptor limit only inside a subprocess.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/pipedemo1/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
