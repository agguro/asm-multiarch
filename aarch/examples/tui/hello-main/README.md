# Return from assembly main

Return from assembly main. The [startup adapter](../../../lib/system/start_main.s) passes argc, argv and envp. Main preserves its frame across print and returns the status in w0. The historical qmake build is retired and the message follows the maintained main example.

The [x86_64 example](../../../../x86_64/examples/tui/hello-main/README.md)
documents the baseline. This Armv8-A Linux PIE needs no CRT or libc.
Run `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/hello-main.stripped`.
Expect “Hello world from main” and a newline with no input. Complete output
gives status 0 and a failed write gives 1.

Use `make listing` for the assembly listing and `make test-all` for
static PIE checks and QEMU output and write-error tests of the stripped
release and DWARF builds.
