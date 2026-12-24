# Linux process helpers

[wait_child](wait_child.s) follows [the x86_64 helper](../../../x86_64/lib/ipc/wait_child.s).
It takes a PID in x0, zero for the current process group or -1 for any
child. It blocks and retries EINTR. It returns PID in x0 and raw status
in w1, or negative errno and zero. Armv8-A AAPCS64, clobbers x0–x4, x8
and NZCV. No dependencies.

With [the cross tools](../../README.md), use `make` for ipc.a and ipc.so
under build/release/default. `make test-all` passed three disposable
children per QEMU mode with status 37 and ECHILD after reaping.
`make check` inspects the objects. `make clean` removes local builds.

[decimal_line](decimal_line.s) ports the GNU GPL v3
[IPC formatter](../../../x86_64/lib/ipc/decimal_line.s) from forkprimer.
Supply unsigned x0, message x1 and length x2, with 21 writable bytes
after the message. It appends ASCII decimal and a newline, returning
the updated length in x2. It preserves x1 and may change x0, x2–x9
and NZCV. EXTR moves one byte across each register boundary, reproducing
the original carry chain across three registers. Both archive-linked
probes passed a UINT64_MAX check including the prefix and end guard.

[install_signal](install_signal.s) takes a signal in w0, handler address
in x1 and Linux flags in x2 without SA_RESTORER. Returns zero or negative
errno in x0 and may change x0–x3 and x8. The 32-byte kernel action holds
the handler, flags, unused restorer and empty eight-byte mask. Linux
supplies the AArch64 signal return trampoline. The [x86_64 wrapper](../../../x86_64/lib/ipc/install_signal.s)
supplies its own restorer. The archive-linked QEMU probes checked EINVAL
for signal zero and two successive SIGUSR1 deliveries to the probe itself.

[ipc_key](ipc_key.s) follows [the x86_64 ftok helper](../../../x86_64/lib/ipc/ipc_key.s).
Pass a NUL-terminated path in x0 and a nonzero project byte in w1.
The routine opens for metadata only, calls fstat and closes the descriptor.
It returns a zero-extended 32-bit key or negative errno in x0. It uses
128 stack bytes and may change x0–x6, x8 and flags. The key combines
the project byte, low device byte and low 16 inode bits. Collisions
are possible. Require exclusive creation for new objects.
Both QEMU modes matched host libc ftok for a private file and project
byte 255 and returned ENOENT on a missing path.
