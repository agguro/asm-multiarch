# sigfpe on AArch64

Handle a self-directed SIGFPE on reaching a zero divisor.

The countdown in nasm-archive/examples/interprocess-communication/sigfpe.asm
includes zero. AArch64 SDIV returns zero for that divisor. The original
x86 hardware FPE_INTDIV trap is inapplicable here. After checking that
zero result the program targets its own thread with tgkill. The handler
checks SI_TKILL, saved PC after svc and the zero operand in saved x20.
The AArch64 Linux ucontext has a 16-byte aligned sigcontext at byte 176,
with the general registers after the eight-byte fault address.

CONFIG=archive reports and exits. CONFIG=retry follows the subtree
continuation by changing saved x20 to one, returning via the kernel
trampoline and retrying the same division. It checks the resulting
quotient before announcing normal completion. Tests disable core dumps
and require a single diagnostic.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/sigfpe/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF Armv8-A Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
