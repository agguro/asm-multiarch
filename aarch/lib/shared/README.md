# Exported, local and external data

This Armv8-A port follows nasm-archive/examples/libraries/shared/shared.asm
and the [maintained x86_64 library](../../../x86_64/lib/shared/README.md).
The original references the NASM 2.14.02 manual, page 120, for GOT access.
A sized export alone does not force the linker to copy data into a client.

All routines take no arguments. getversion compares the 32-bit GLib major
via a relocated pointer and via the GOT. It returns the unsigned value
in x0 or zero on disagreement and clobbers x0, x1 and flags.
getversionstring1 and getversionstring2 return borrowed addresses in x0.
The exported versionstring1 is writable and must retain an in-bounds NUL.
The other string is local and read-only. printversionstring1 and
printversionstring2 return printf's signed result in w0 and may clobber
volatile registers. The fixed %s format treats percent signs literally.

Use `make` for normal binding or `make BINDING=symbolic debug` for DWARF
and -Bsymbolic. The SONAME libshared.so and the .1, .1.0 and shared.so
links select libshared.so.1.0.0. Use `make test-all` for both bindings
and modes. All four passed QEMU user tests of relocations, version links,
pointer identity, exact output, lengths and data mutation with target
libc and a four-byte GLib variable fixture in libmajor.so.
`make CONFIG=system check` failed for missing target libglib-2.0.so.0.
The real GLib path remains unrun.
