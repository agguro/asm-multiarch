# Link one archive and one shared library

This port of nasm-archive/examples/libraries/libexample.asm follows
[the maintained client](../../../../x86_64/examples/libraries/libexample/README.md).
The first line comes from [writestring](../../../lib/static/README.md)
in libstatic.a. The remaining lines come from [libshared.so](../../../lib/shared/README.md).
The Armv8-A PIE checks the major version, compares an exported address
with a relocated pointer, verifies that the local address differs and
calls fflush before the exit syscall.

`make` builds private library copies for this client with default binding.
Use `make debug BINDING=symbolic` for DWARF and -Bsymbolic. Listings
accompany both modes. $ORIGIN locates the shared library and the
libmajor.so data fixture from a separate working directory.
`make variants` passed both modes and bindings with target libc under
QEMU user, checking exact lines with lazy and immediate binding and
failure on /dev/full. `make CONFIG=system check` failed for missing
target libglib-2.0.so.0. The real GLib path remains unrun.
