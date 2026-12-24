# Link the greeting from a static archive

The [subtree and staging example](../../../../x86_64/examples/libraries/static-library/README.md)
exports two case-sensitive symbols. WriteString takes bytes x0 and length
x1, returns the raw stdout write result in x0 and clobbers x0–x2 and x8.
Exit takes no arguments and ends the calling thread with status zero.
The client handles failed or short writes separately. For the distinct
fixed message see [writestring](../../../lib/static/README.md).

Use `make` for stripped release with libhello.a or `make debug` for DWARF
and libhello-dev.a. Both emit listings. DWARF replaces historical STABS.
The Armv8-A PIE runs without an interpreter or runtime library.
`make test-all` passed symbol and ELF checks, the greeting and /dev/full
under QEMU in both modes. Native `make callgrind` remains unrun.
