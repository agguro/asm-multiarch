# Handwritten ELF64 for Linux on RV64GC

The [x86 implementation](../../../x86_64/non-pie/elf64header/README.md)
maps the archive examples/system/elf64header and both former TUI copies.
The system version reuses one supervisor call for write and exit
(`make CONFIG=shared`). The basics version uses two (`make CONFIG=separate`).
Both take nine four-byte instructions with RVC disabled. The shared version branches
back with a fresh syscall number in a7. Both ignore the result in a0.

GNU as, ld and objcopy emit a flat 170-byte file with a 64-byte ELF header and one
56-byte RX program header. Absolute load and entry addresses 0x400000 and
0x400078 require ET_EXEC. No interpreter or section table is needed.
DWARF remains in the debug object. Run `make test-all` to build both
layouts in release and debug, inspect bytes and disassembly, check headers
and run through qemu-riscv64 with normal stdout and /dev/full. Both exit
zero. After make, `qemu-riscv64 build/release/shared/elf64header` prints
`Hello, world!` and a newline. Use `make clean` to remove build products.
