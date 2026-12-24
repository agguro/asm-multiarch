# Link the greeting from a static archive

The [subtree and staging example](../../../../x86_64/examples/libraries/static-library/README.md)
exports two case-sensitive symbols. WriteString takes bytes a0 and length
a1, returns the raw stdout write result in a0 and clobbers a0–a2 and a7.
Exit takes no arguments and ends the calling thread with status zero.
The client handles failed or short writes separately. For the distinct
fixed message see [writestring](../../../lib/static/README.md).

Use `make` for stripped release with libhello.a or `make debug` for DWARF
and libhello-dev.a. Both emit listings. DWARF replaces historical STABS.
The RV64GC PIE runs without an interpreter or runtime library.
`make test-all` passed symbol and ELF checks, the greeting and /dev/full
under QEMU in both modes. Native `make callgrind` remains unrun.
