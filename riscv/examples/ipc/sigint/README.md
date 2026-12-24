# sigint on RISC-V 64

Interrupt a line read with SIGINT and resume input.

GNU GPL v3 subtree example dated 28 August 2014, based on
[Beej’s guide](http://beej.us/guide/bgipc/output/html/multipage/signals.html#catchsig).
The [signal wrapper](../../../lib/ipc/README.md) installs SA_RESTART.
The handler prints a notice and returns to the Linux trampoline.
The program echoes at most 199 bytes and a newline, one byte at a time,
draining excess input. Empty EOF produces just the prompt. Terminal
line discipline may discard pending input on Ctrl-C. Tests send signals
only to the isolated subprocess, using a pipe for the partial line.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/sigint/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
