# threads on RISC-V 64

Share a budget of 100,000 colored lines across three Linux threads.

The [raw thread example](http://nullprogram.com/blog/2015/05/15/) in
nasm-archive/examples/interprocess-communication/threads.asm uses mmap
and clone. Each new 4 MiB stack holds a synthetic return address in a
16-byte slot. Loading ra from the active stack lets the same RET enter
the worker or return to its caller. No private TLS or libc is involved.
Mappings last until process exit.

QEMU rejected the original clone flags with EINVAL. Only on that error
the program retries with all original flags plus CLONE_SYSVSEM, sharing
semaphore undo state. This program performs no semaphore operations.
The original flags alone remain untested on native RISC-V 64.

AMOADD.D decrements the line count atomically and returns the previous
value. Each thread reserves one line before publishing its arrival with
AMOADD.W.AQRL. A load followed by FENCE R,RW after the third arrival
acquires those reservations. A nonnegative new count grants another line. Errors
terminate the entire group. Tests capture output to avoid flooding a
terminal and allow arbitrary scheduling.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/threads/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
