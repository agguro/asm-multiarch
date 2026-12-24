# Build a Linux PIE with CMake and direct binutils

Build a Linux PIE with CMake and direct binutils. The NASM example increments zero to form stdout. Linux AArch64 takes its distinct write number in x8. `make cmake-test` builds Debug and Release in separate directories without a compiler or CRT. The historical Apple branch is outside the Linux target.

The [x86_64 example](../../../../x86_64/examples/tui/cmake-hello/README.md)
documents the baseline. This Armv8-A Linux PIE needs no CRT or libc.
Run `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/cmake-hello.stripped`.
Expect “Hello world” and a newline with no input. Complete output
gives status 0 and a failed write gives 1.

Use `make listing` for the assembly listing and `make test-all` for
static PIE checks and QEMU output and write-error tests of the stripped
release and DWARF builds.
