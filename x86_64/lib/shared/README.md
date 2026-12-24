# A shared library with exported and local data

All functions take no arguments and use the Linux AMD64 SysV ABI.
GNU make and binutils link against GLib 2 and libc. No GTK widgets
are needed. The library version is independent of the GLib version.

| Symbol | Result or storage | Clobbers |
| --- | --- | --- |
| getversion | RAX = GLib major version, zero on disagreement | RAX, RDX, flags |
| versionstring1 | Exported writable NUL-terminated byte array | Keep the NUL within the object |
| getversionstring1 | RAX points to versionstring1 through the GOT | RAX |
| getversionstring2 | RAX points to the local read-only string | RAX |
| printversionstring1, printversionstring2 | EAX = printf result for the indicated string | SysV volatile registers and flags |

Both pointers are borrowed. A local helper loads the GLib variable's
address through a relocated pointer. A second load uses its GOT entry.
The two 32-bit values are compared. Reading eight bytes would extend
beyond GLib's guint. The print functions tail-call printf through the
PLT with a fixed %s format so a percent sign in writable data is literal.

## Build and verification

Run `make` for normal symbol binding, or `make BINDING=symbolic` to
bind internal references to local definitions with -Bsymbolic. Add
`MODE=debug` for DWARF. Each mode and binding has a separate directory.
The original SONAME libshared.so and links .so, .so.1 and .so.1.0 point
to libshared.so.1.0.0. The staging alias shared.so is available too.

`make -j4 test-all` passed all four builds. The [Python test](../../tests/libraries/shared.py)
checks dependencies, binding flags, relocations, version links, GLib
value, both pointers, exported data mutation and exact printed bytes.
The first historical message describes placement in the program's data
section. Exporting a sized symbol alone does not force a copy relocation.

## Source history

The NASM versions in `nasm-archive/examples/libraries/shared` and
`x86_64/examples/tui/libraries/shared` teach GOT and local addressing.
The subtree aligns printf calls and narrows the dependency to GLib.
The references in `nasm-review/examples/libraries/shared` and
`x86_64_consolidated/libraries/shared` use RIP-relative addressing.
The staging client also demonstrates symbolic binding. The original
references the NASM 2.14.02 manual, page 120, for GOT addressing.
