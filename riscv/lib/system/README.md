# Enter assembly main without a CRT

[start_main.s](start_main.s) adapts the [Linux startup shim](../../../x86_64/lib/system/start_main.s)
from staging common/start.s. Link it once with an RV64GC LP64D main
instead of another _start. It clears the frame pointer, preserves stack
alignment and supplies argc, argv and envp in a0, a1 and a2. Linux exit
receives the integer result in a0. No constructors or cleanup run.

With [cross tools](../../README.md), use `make` and
`env -i K=V qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/entry A B`.
The probe exits 37 silently. `make test-all` checks this, an altered
environment and a missing argument (both return one) in release and debug.

## Raw Linux system helpers

The separate system.a and system.so follow the [x86_64 system
library](../../../x86_64/lib/system/README.md), NASM library sources
`c/{pagesize,ftok}.asm`, their C-CPP snippets and `system/sleep.asm`.
Use the LP64D register contracts below. All three are independent of libc.

- [ftok](ftok.s) takes a NUL-terminated path in a0 and project ID in a1.
  The low project byte, low device byte and low inode word form a
  zero-extended 32-bit key in a0. Errors return negative errno. Keys may
  collide. No IPC objects are created. Like [ipc_key](../ipc/ipc_key.s)
  this uses O_PATH to follow links and avoid blocking on FIFOs. This
  variant accepts zero, sets close-on-exec and propagates close errors.
- [pagesize](pagesize.s) takes no arguments and returns a byte count or
  -1 in a0. Double the candidate until unmapping the second half of a
  private anonymous span succeeds. Release only the remaining half on
  success and retry only for EINVAL. Requires mmap and munmap permission.
- [sleep](sleep.s) passes signed seconds in a0 to nanosleep. It returns
  zero or negative errno in a0 without retry or remaining-time output.
  Avoid mixing this raw syscall API with the libc symbol of the same name.

`make test-all` checks the entry and both library builds. QEMU probes
passed 1,032 keys across temporary directories, files, links and FIFOs
under a reduced descriptor limit, plus missing paths. Each build also
matched the host's 4,096-byte page size 128 times and passed negative,
zero, one-second and timer-interrupted sleeps. Mapping and close failures
were not injected. The page comparison assumes matching guest and host
base page sizes.
