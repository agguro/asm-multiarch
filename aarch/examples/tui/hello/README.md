# Write a greeting with direct Linux syscalls

Write a greeting with direct Linux syscalls. The archive basic hello uses two syscalls. The target checks the full byte count including the newline.

The [x86_64 example](../../../../x86_64/examples/tui/hello/README.md)
documents the baseline. This Armv8-A Linux PIE needs no CRT or libc.
Run `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/hello.stripped`.
Expect “Hello world!” and a newline with no input. Complete output
gives status 0 and a failed write gives 1.

Use `make listing` for the assembly listing and `make test-all` for
static PIE checks and QEMU output and write-error tests of the stripped
release and DWARF builds.
