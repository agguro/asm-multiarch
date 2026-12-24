# sigusr on RISC-V 64

Report a PID once per second until SIGUSR1 arrives.

GNU GPL v3 subtree example dated 28 August 2014, based on
[Beej’s guide](http://beej.us/guide/bgipc/output/html/multipage/signals.html#catchsig).
The [IPC helpers](../../../lib/ipc/README.md) format the PID and install
the action with SA_RESTART. The handler sets just one byte. The main
loop checks it after nanosleep, including EINTR, and prints the final
notice. Direct execution continues until signalled. Prefer the bounded
test that verifies its own subprocess PID before stopping, resuming
and signalling it.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/sigusr/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
