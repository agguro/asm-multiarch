# AArch64 process entry

[start_main.s](start_main.s) adapts the Linux initial stack for assembly
main functions. It follows 9ed3809f0:x86_64_consolidated/common/start.s
and the [maintained entry](../../../x86_64/lib/system/start_main.s).
Link the assembled object once in a direct GNU ld PIE. Include
`-I ../../include` when assembling from this directory. No CRT is needed.

At entry to main, x0 holds argc, x1 points to argv and x2 points to envp.
Both vectors are null terminated and belong to the initial stack.
SP remains 16-byte aligned, x29 is zero and x30 holds the return address.
Follow AAPCS64 and return an integer in w0. The adapter calls Linux exit
without running destructors.

Use [the cross tools](../../README.md) with `make` and
`env -i K=V qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/entry A B`.
Expect silent status 37. `make entry-test` passed that case and status 1
for an incorrect environment or argument count in both modes. Use
`make check`, `make disasm` or `make clean` for inspection and cleanup.

## Raw Linux system helpers

The separate system.a and system.so follow the [x86_64 system
library](../../../x86_64/lib/system/README.md), NASM library sources
`c/{pagesize,ftok}.asm`, their C-CPP snippets and `system/sleep.asm`.
Use the AAPCS64 register contracts below. All three are independent of libc.

- [ftok](ftok.s) takes a NUL-terminated path in x0 and project ID in w1.
  The low project byte, low device byte and low inode word form a
  zero-extended 32-bit key in x0. Errors return negative errno. Keys may
  collide. No IPC objects are created. Like [ipc_key](../ipc/ipc_key.s)
  this uses O_PATH to follow links and avoid blocking on FIFOs. This
  variant accepts zero, sets close-on-exec and propagates close errors.
- [pagesize](pagesize.s) takes no arguments and returns a byte count or
  -1 in x0. Double the candidate until unmapping the second half of a
  private anonymous span succeeds. Release only the remaining half on
  success and retry only for EINVAL. Requires mmap and munmap permission.
- [sleep](sleep.s) passes signed seconds in x0 to nanosleep. It returns
  zero or negative errno in x0 without retry or remaining-time output.
  Avoid mixing this raw syscall API with the libc symbol of the same name.

`make test-all` checks the entry and both library builds. QEMU probes
passed 1,032 keys across temporary directories, files, links and FIFOs
under a reduced descriptor limit, plus missing paths. Each build also
matched the host's 4,096-byte page size 128 times and passed negative,
zero, one-second and timer-interrupted sleeps. Mapping and close failures
were not injected. The page comparison assumes matching guest and host
base page sizes.
