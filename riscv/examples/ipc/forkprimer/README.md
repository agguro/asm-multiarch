# forkprimer on RISC-V 64

Report parent and child PIDs and an interactive exit status.

GNU GPL v3, original 64-bit example dated 24 August 2014, based on
[Beej’s Guide to IPC](http://beej.us/guide/bgipc/output/html/multipage/fork.html).
Try `printf '255\n' | qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/forkprimer`.

Linux clone with SIGCHLD supplies fork semantics. The child takes the low
nibble of each of the first three bytes, stopping at NUL, LF or EOF.
It shifts and adds modulo 256, then drains the rest of the line.
Thus abc gives 123 and 256 gives zero. The parent waits for that child
and reports its normal exit byte. The demonstration itself returns zero
on success. Lines may interleave before the wait completes.

The [IPC library](../../../lib/ipc/README.md) packs digits across three
registers using shifts and OR for the original carry chain.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/forkprimer/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
