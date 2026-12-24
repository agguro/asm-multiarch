# A greeting across two objects

The [NASM Automake project](../../../../nasm-archive/support/Examples/Builds/automake/hello/)
and [x86 port](../../../../x86_64/examples/tui/hello-functions/README.md)
pass a pointer and length. Here [print](../../../lib/io/README.md)
accepts a0 and a1 and supplies stdout to write_span.

With the [RV64GC tools](../../../README.md), use `make` and
`qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/hello-functions.stripped`.
Expect `Hello world!` and LF, exit zero or one on error. Use `make listing`
or `make no-debug`. `make automake-test` runs autoreconf and configure in
build without installing files. `make test-all` checks both direct and
Automake binaries under QEMU user with a pipe and read-only stdout.
