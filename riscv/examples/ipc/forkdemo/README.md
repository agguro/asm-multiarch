# forkdemo on RISC-V 64

Animate three binary counters with distinct periods and process IDs.

Like nasm-archive/examples/interprocess-communication/forkdemo.asm,
the parent forks twice, making the children siblings. Linux clone with
SIGCHLD gives each process a private row. Each caches its PID backwards
and toggles one ASCII digit with XOR. The parent runs 15 one-second ticks,
the first child 21 half-second ticks and the second 15 two-second ticks.
The parent reaps both before restoring the cursor. Errors return 1.

Running the binary clears an ANSI terminal and hides the cursor for about
30 seconds. Restore it with `printf '\033[?25h'` if interrupted. Pass -f
to scale delays by 1/500. Tests capture the output and check each sequence
independently. Use `make full` for the normal timing check, passed in release.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/forkdemo/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
