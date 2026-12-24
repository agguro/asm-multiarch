# Call print across object files

Call print across object files. The NASM Automake example passes a pointer and length. Here x0 and x1 reach the [print adapter](../../../lib/io/print.s), which tail-calls write_span. `make automake-test` runs autoreconf and configure in build/ and checks debug and stripped binaries without installing them.

The [x86_64 example](../../../../x86_64/examples/tui/hello-functions/README.md)
documents the baseline. This Armv8-A Linux PIE needs no CRT or libc.
Run `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/hello-functions.stripped`.
Expect “Hello world!” and a newline with no input. Complete output
gives status 0 and a failed write gives 1.

Use `make listing` for the assembly listing and `make test-all` for
static PIE checks and QEMU output and write-error tests of the stripped
release and DWARF builds.
