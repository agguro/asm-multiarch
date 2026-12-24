# exeapp3 on RISC-V 64

Pass a single environment entry to a local Bash script.

The child follows nasm-archive/examples/interprocess-communication/exeapp3.asm.
It passes TESTVAR=123456 to test.sh beside the launcher. Each vector has
its own NULL terminator. The parent propagates the child status, including
127 on failed exec. Only the build copy of the subtree script is executable.
Run `env -i build/release/default/test.sh` to see the unset branch.

Tests use strace with a conflicting synthetic variable to inspect the actual
execve call. QEMU runs the launcher and host Bash runs the script.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/exeapp3/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
