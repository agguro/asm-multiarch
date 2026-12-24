# exeapp2 on RISC-V 64

Pass hello and world to the argument display.

The child follows nasm-archive/examples/interprocess-communication/exeapp2.asm
by sharing the last argv slot with the empty environment. CONFIG=archive
counts only the two user arguments. The default subtree counts three
and prints a final space. CONFIG=staging also uses ./arguments as argv[0].

Each selection builds its own [arguments](../../tui/arguments/README.md)
as a self-contained PIE alongside the launcher. As in [exeapp1](../exeapp1/README.md),
the parent returns the child status, including 127 for a missing helper.
Tests use strace and require binfmt support on cross hosts.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/exeapp2/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
