# exeapp1 on RISC-V 64

Launch the sibling greeting with empty or named argv.

The archive selection preserves nasm-archive/examples/interprocess-communication/exeapp1.asm
with an empty argument vector. The named selection supplies hello as argv[0].
Both use an empty environment. Linux clone with SIGCHLD creates the child,
which resolves the sibling via /proc/self/exe and builds aligned stack vectors.
The parent waits for that PID and returns its exit code. Setup or exec failure
exits 127 in the child. Clone or wait failure and abnormal termination exit 1.

The syscall-only child uses a PIE without an interpreter so it also works
under host binfmt emulation without loader environment variables. Tests need
strace and RISC-V 64 binfmt support on a cross host. They verify the actual
execve vectors, greeting and missing companion from a separate directory.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/exeapp1/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
