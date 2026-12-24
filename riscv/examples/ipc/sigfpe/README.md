# sigfpe on RISC-V 64

Handle a self-directed SIGFPE on reaching a zero divisor.

The countdown in nasm-archive/examples/interprocess-communication/sigfpe.asm
includes zero. RV64 DIV returns -1 for that divisor. The original
x86 hardware FPE_INTDIV trap is inapplicable here. After checking that
quotient the program targets its own thread with tgkill. The handler
checks SI_TKILL, saved PC after ecall and the zero operand in saved s2.
The RISC-V 64 Linux ucontext has a 16-byte aligned sigcontext at byte 176,
starting with the PC and followed by registers x1 through x31. The
operand s2 occupies slot 18. See asm/ucontext.h and asm/ptrace.h.

CONFIG=archive reports and exits. CONFIG=retry follows the subtree
continuation by changing saved s2 to one, returning via the kernel
trampoline and retrying the same division. It checks the resulting
quotient before announcing normal completion. Tests disable core dumps
and require a single diagnostic.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/sigfpe/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
