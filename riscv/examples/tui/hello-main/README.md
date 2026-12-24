# Greeting through a returning main

This [x86 greeting](../../../../x86_64/examples/tui/hello-main/README.md)
retains the assembly frame from the retired build experiment. Here the
[entry shim](../../../lib/system/README.md) calls RV64GC LP64D main,
which saves s0 and ra, calls [print](../../../lib/io/README.md) and
returns zero or one on write failure.

Run `make` and
`qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/hello-main.stripped`.
Expect `Hello world from main` followed by LF.
Use `make test-all` for the listing, PIE checks and QEMU pipe and
read-only stdout tests in stripped release and DWARF builds.
