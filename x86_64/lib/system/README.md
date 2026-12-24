# Linux AMD64 system helpers

Use make for the archive and normal/debug shared objects; make check for
style and ELF checks, make test for bounded native tests or make smoke
for quick checks. Also make size, make disasm and make clean. No runtime
dependencies. Assemble with -I ../../include when building from here.

## Whole-second delay

[sleep](sleep.s) takes signed seconds in RDI and returns zero or a negative
Linux errno in RAX. It uses [the native timespec fields](../../include/linux/time.inc)
on the stack. RDI, RSI, RCX, R11 and flags are volatile. This is the original
raw syscall convention, **not** libc sleep. The caller handles interruption;
the routine does not retry or report remaining time.

The NASM library module and System.Sleep copy are byte-identical. The
review and staged versions expand the unistd macro to syscall 35. Native
tests passed zero, negative, timer-interrupted and one-second requests
for each build. The separate historical five-second TUI program is not
the library and is tracked under its own example key.

## Mapping alignment

[pagesize](pagesize.s) takes no arguments and returns a page size in RAX,
or -1 on failure. Only RCX, R11 and flags are clobbered. Requires Linux
mmap and munmap and [mapping constants](../../include/linux/mapping.inc).
It creates temporary private PROT_NONE mappings, not files. The first
power-of-two midpoint that can be unmapped gives the base page size.

The NASM library and snippet are duplicates; the subtree changes the
include. Their review and system staging copies preserve the doubling
algorithm but unmap the full span after the second half may already have
been reused. Cleanup now releases only memory still owned, retries only
an unaligned midpoint (EINVAL), and checks release status. A policy
denying munmap may prevent cleanup; do not run in such a sandbox.

Native normal and DWARF tests each matched sysconf (4096) on 128 probes
and found unchanged mappings in /proc/self/maps. Failure paths were not
injected. The original source attribution is retained in pagesize.s.

## File-based IPC keys

[ftok](ftok.s) takes a NUL-terminated path in RDI and project number in
RSI. RAX returns a zero-extended 32-bit key or negative kernel errno.
Only RCX, R11 and flags are clobbered. See [file.inc](../../include/linux/file.inc).
The project byte occupies bits 31..24, the device byte 23..16 and the
inode's low word 15..0. Keys can collide; no IPC resource is created.

The two identical NASM inputs, their review copies, System.Ftok and the
TUI helper all use open and fstat. The TUI version additionally clobbered
RBX. The staged helper used static storage and did not close the descriptor.
This implementation uses private stack storage and closes even on fstat
failure. Linux O_PATH with O_CLOEXEC permits metadata-only access without
blocking on a FIFO or requiring read permission. It follows symlinks.

Native tests in both builds passed 1,032 keys for a temporary directory,
regular file, symlink and FIFO against stat, plus ENOENT and unchanged
descriptor sets. No real queues are opened or removed.

## Assembly main startup

[start_main.s](start_main.s) is a separately linked entry object, not
part of system.a. Linux process entry supplies an aligned stack. It calls
main with RDI = argc, RSI = argv, RDX = envp and exits with EAX. There
are no CRT initializers or exit handlers. See the [assembly main example](../../examples/tui/hello-main/README.md).

Run `make entry-test` to link a small assembly main against both
start_main objects. The probe checks the stack alignment, cleared frame
pointer, argc, two arguments, vector terminators and one synthetic
environment entry. Linux must receive the returned status 37.
