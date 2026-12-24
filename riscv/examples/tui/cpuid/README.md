# Linux guest ISA identification

The [x86 vendor example](../../../../x86_64/examples/tui/cpuid/README.md)
and nasm-archive/examples/basics/cpuid.asm probe the ID flag before
executing CPUID. Linux RV64 user code cannot read the machine vendor
CSR directly. This port identifies the guest ISA using AT_HWCAP on
the initial stack. It reports the subset I, M, A, F, D, C and V in
canonical order. This list omits multi-letter extensions and cannot
identify a manufacturer.

Use `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu -cpu rv64,v=false build/release/subtree/cpuid`.
The subtree version tests masks and prints three spans. The archive
selection shifts then masks and patches one writable message. Missing
I or failed output exits 1. Run `make variants` to check both paths
with V disabled and enabled, a masked I bit, stripped release copies,
DWARF and failed output.
