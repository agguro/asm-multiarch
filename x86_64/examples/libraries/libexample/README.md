# Link one static archive and one shared library

The first line comes from [writestring](../../../lib/static/README.md)
linked into the executable. The two version strings come from
[libshared.so](../../../lib/shared/README.md). The program checks the
GLib major version, compares the exported string address with a loader
relocation and verifies the private string has a separate address.
It flushes libc output before the raw Linux exit syscall.

GNU make and binutils build the Linux AMD64 PIE with GLib and libc.
Each mode and binding builds its own library copies from the maintained
sources. The loader searches the executable directory via `$ORIGIN`.
No installation or working-directory library search is required.

- `make` builds release with normal binding.
- `make debug BINDING=symbolic` builds DWARF with the staging -Bsymbolic
  library option. Both modes generate listings.
- `make -j4 variants` passed both modes of both bindings. The
  [Python test](../../../tests/libraries/libexample.py) verifies all
  three lines through a pipe from a temporary working directory with
  lazy and immediate binding. Redirecting to /dev/full exits one.

The identical NASM clients in `nasm-archive/examples/libraries` and
`x86_64/examples/tui/libraries/example` link a static archive and a
shared object. The subtree uses sibling paths and a local symlink.
The GNU-as references are `nasm-review/examples/libraries/libexample.s`
and `x86_64_consolidated/libraries/libexample/libexample.s`. This
version retains staging's explicit flush and relative loader path.
