# threads on AArch64

Share a budget of 100,000 colored lines across three Linux threads.

The [raw thread example](http://nullprogram.com/blog/2015/05/15/) in
nasm-archive/examples/interprocess-communication/threads.asm uses mmap
and clone. Each new 4 MiB stack holds a synthetic return address in a
16-byte slot. Loading x30 from the active stack lets the same RET enter
the worker or return to its caller. No private TLS or libc is involved.
Mappings last until process exit.

QEMU rejected the original clone flags with EINVAL. Only on that error
the program retries with all original flags plus CLONE_SYSVSEM, sharing
semaphore undo state. This program performs no semaphore operations.
The original flags alone remain untested on native AArch64.

LDXR and STXR decrement the line count atomically. Each thread reserves
one line before publishing its arrival with LDAXR and STLXR. LDAR waits
for three arrivals. A nonnegative new count grants another line. Errors
terminate the entire group. Tests capture output to avoid flooding a
terminal and allow arbitrary scheduling.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/threads/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF Armv8-A Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
