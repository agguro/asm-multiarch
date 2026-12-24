# Linux process helpers

[wait_child](wait_child.s) follows [the x86_64 helper](../../../x86_64/lib/ipc/wait_child.s).
It takes a PID in a0, zero for the current process group or -1 for any
child. It blocks and retries EINTR. It returns PID in a0 and raw status
in a1, or negative errno and zero. RV64GC LP64D, clobbers a0–a4, a7
and t6. No dependencies.

With [the cross tools](../../README.md), use `make` for ipc.a and ipc.so
under build/release/default. `make test-all` passed three disposable
children per QEMU mode with status 37 and ECHILD after reaping.
`make check` inspects the objects. `make clean` removes local builds.

[decimal_line](decimal_line.s) ports the GNU GPL v3
[IPC formatter](../../../x86_64/lib/ipc/decimal_line.s) from forkprimer.
Supply unsigned a0, message a1 and length a2 with 21 writable bytes
after the message. It appends ASCII decimal and a newline, returning
the updated length in a2. It preserves a1 and may change a0, a2–a7
and t0–t2. Shifts and OR move one byte across each register boundary
to reproduce the original carry chain. The probe checks UINT64_MAX,
the prefix, the returned span and the end guard.

[install_signal](install_signal.s) takes a signal in a0, a handler in
a1 and flags in a2. It returns zero or negative errno in a0 and may
change a0–a3 and a7. The Linux RV64 kernel action has three eight-byte
fields in 32 bytes of 16-byte-aligned stack storage. The handler and flags
precede an empty signal mask. The kernel supplies the signal return
trampoline. Omit the restorer used by the
[x86_64 wrapper](../../../x86_64/lib/ipc/install_signal.s).
The probes check EINVAL for signal zero and two SIGUSR1 deliveries
to the calling process.

[ipc_key](ipc_key.s) follows [the x86_64 ftok helper](../../../x86_64/lib/ipc/ipc_key.s).
Supply a NUL-terminated path in a0 and a nonzero project byte in a1.
It opens the file for metadata only, obtains its device and inode and
closes the descriptor. The result in a0 is a zero-extended 32-bit key
or negative errno. It uses 128 bytes of stack and may change a0–a7 and t0.
Only eight device bits and sixteen inode bits enter the key alongside
the project byte. Use exclusive creation to detect collisions. Tests
compare with libc ftok for project 255 and check a missing path.
