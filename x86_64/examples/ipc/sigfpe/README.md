# A deliberate integer divide fault

Run `make` and `build/release/archive/sigfpe`. The program divides each
counter value by itself. JGE includes zero, causing SIGFPE even though
IDIV uses integers. The archive, review and staging versions report the
fault and exit. The signal handler checks FPE_INTDIV, saved RIP and
saved RAX before accepting the expected exception.

`make CONFIG=retry` builds the subtree continuation. The handler sets
saved RAX to one in the Linux AMD64 ucontext. The [restorer](../../../lib/ipc/install_signal.s)
calls rt_sigreturn, restoring the mask and retrying the same instruction
with 1 divided by 1. RCX then decrements to minus one. This avoids returning
directly into interrupted code with a signal frame still on the stack.
The registration failure message is reserved for actual errors.

`make variants` checks both streams and failed diagnostic writes in
release and DWARF builds with core dumps disabled. The historical notes
cite [Beej's signal example](http://beej.us/guide/bgipc/output/html/multipage/signals.html#catchsig)
and [64-bit signal structures](http://syprog.blogspot.be/2011/10/iterfacing-linux-signals.html).
