# Two direct Linux greetings

The [basic archive](../../../../nasm-archive/examples/basics/hello.asm)
and [x86 port](../../../../x86_64/examples/tui/hello/README.md) print
`Hello world!` and a newline. The default checks the write count and
exits one on failure. Select `make VARIANT=banana` for the
[existing board example](../../../banana-piF3/basics/hello/hello.s)
with its mString macro, `Hello, World!` and unconditional exit zero.
Both use local PC-relative addressing in an RV64GC LP64D PIE.

With the [cross tools](../../../README.md), use `make` and
`qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/hello.stripped`.
No input is required. `make listing` generates a listing and `make test-all`
checks both stripped release and DWARF builds of both variants. QEMU user
passed exact output and read-only stdout for all four. No board run.
