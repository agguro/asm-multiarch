# CMake and direct binutils

The [NASM project](../../../../nasm-archive/support/Examples/Builds/cmake/src/asm/hello.asm)
increments zero to obtain both stdout and the AMD64 write number.
The [Linux x86 port](../../../../x86_64/examples/tui/cmake-hello/README.md)
checks the output count. Here a0 becomes one while a7 receives 64.

Use [RV64GC LP64D tools](../../../README.md) with `make` and
`qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/cmake-hello.stripped`.
Expect `Hello world` and LF, status zero on success or one on failure.
`make cmake-test` uses CMake 3.16 or later with GNU as and ld and no
compiler. `make test-all` checks Debug and Release through both systems,
including read-only stdout, ELF inspection and an assembler listing.
