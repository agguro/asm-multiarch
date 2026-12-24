# GLib hash table with pointer keys

Insert ten key-value pairs, visit seven entries, then destroy the table.
The four Renato entries use the same address. GLib's direct hash and
equality functions compare pointer identities, so the final value is
“Stubby toes”. The callback passes its user data as the arrow separator.
Static strings outlive the table.

The historical %d truncated key pointers. The callback now prints them
with %p. The test checks distinct nonzero addresses and the complete
mapping independently of address values and traversal order.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE directly against GLib 2
and libc. All fixtures are embedded. No display is needed.

```sh
make
./build/release/hash
make debug
make -j4 test-all
valgrind --leak-check=full ./build/debug/hash
```

The archive's strip option is available as `make strip`, which builds the
stripped release separately from DWARF. Native Python 3 tests passed
five runs per mode with immediate symbol binding and fatal GLib warnings.
Memcheck reported zero errors and zero definitely lost bytes in debug.
Some library allocations remained reachable at exit.

## Sources

The [original reference](https://github.com/steshaw/gtk-examples) is
credited by `nasm-archive/examples/gimp-toolkit/glib2.0/hash.asm`.
Its directory Makefile also links GTK and GDK, which this example never
calls. The review version is
`nasm-review/examples/gimp-toolkit/glib2.0/hash.s`.
The maintained version follows the PIE addressing and reduced dependency
set of `x86_64_consolidated/glib/hash/hash.s`.
