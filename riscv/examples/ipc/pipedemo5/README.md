# pipedemo5 on RISC-V 64

Send a sentence across a fork and check the writer’s exit status.

24 August 2014, based on [Beej’s Guide to IPC](http://beej.us/guide/bgipc/output/html/multipage/pipes.html).
CONFIG=archive preserves the wait and completion notices from
nasm-archive/examples/interprocess-communication/pipedemo5.asm.
CONFIG=quoted uses the shorter GNU GPL v3 subtree dialogue.
Both processes close their unused pipe ends. The parent reads exactly
the sentence length into its report, correcting the original oversized
request. The test allows either process to speak first and checks the
ordering required by the transfer and wait.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/pipedemo5/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
