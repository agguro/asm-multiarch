# pipedemo2 on RISC-V 64

Send three numbered greetings from a child to its parent.

Follow the documented direction in nasm-archive/examples/interprocess-communication/pipedemo2.asm
despite its reversed branch labels. Linux clone with SIGCHLD supplies
fork semantics. The child increments the digit in its private greeting.
Each process closes the unused descriptor so a short transmission can
reach EOF. The parent fills a 27-byte subtree-style buffer, reaps the
child and prints only after success. The original one-byte area was too
small. Errors exit 1. Tests limit descriptors only in a subprocess.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/pipedemo2/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
