# A fixed library greeting

[writestring](static.s) follows nasm-archive/examples/libraries/static/static.asm
and the [subtree and staging versions](../../../x86_64/lib/static/README.md).
It takes no arguments and returns a raw Linux write result in x0, including
short counts or negative errno. It changes x0–x2 and x8. The Armv8-A
AAPCS64 leaf makes exactly one syscall and uses no runtime library.

Use `make` for static.a, its libstatic.a alias and static.so, or
`make debug` for DWARF. `make test-all` checks both modes with separate
archive and shared PIE probes. QEMU user tests passed exact text,
byte count, closed stdout returning -EBADF and the archive alias.
The probe emits the raw result as eight bytes on stderr.
