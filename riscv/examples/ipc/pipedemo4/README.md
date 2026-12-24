# pipedemo4 on RISC-V 64

Report pipe descriptors with writev or sequential writes.

GNU GPL v3, 24 August 2014, based on [Beej’s Guide to IPC](http://beej.us/guide/bgipc/output/html/multipage/pipes.html).
CONFIG=vector preserves the seven iovec entries from
nasm-archive/examples/interprocess-communication/pipedemo4.asm.
It emits both labels, both numbers, the quote, payload and closing text
with one writev after the transfer. Short output fails. CONFIG=separate
announces each operation beforehand as in the subtree.
Both use [decimal_line](../../../lib/ipc/README.md) to handle multi-digit
descriptors. Tests use disposable descriptors and a subprocess limit.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/pipedemo4/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
