# pipedemo3 on RISC-V 64

Display a paragraph in plain or counted pipe reads.

CONFIG=archive preserves the 40-byte requests and final blank line of
nasm-archive/examples/interprocess-communication/pipedemo3.asm.
CONFIG=counted selects eight-byte reads with a count and receipt from the
subtree. Both provide storage for the full request plus suffix, correcting
the archive’s 20-byte allocation. The child appends the suffix after the
actual data, including the short last row. The parent closes the writer
and checks the wait status before announcing completion. Failed output
exits 1. Tests limit descriptors only inside a subprocess.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/pipedemo3/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
