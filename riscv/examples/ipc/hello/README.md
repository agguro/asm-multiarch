# hello on RISC-V 64

Print Hello world! and a newline without arguments.

The helper originates in the subtree exeapp1 directory and also
appears in staging. Run with make followed by
`qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/hello`.
write_span retries short and interrupted writes. A failed write exits 1.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/hello/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
