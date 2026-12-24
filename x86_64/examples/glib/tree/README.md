# GLib balanced binary tree

Insert seven static pairs using strcmp for ordering. Look up Fred
and print Loud, then report height and node count. The traversal
prints Fred, John, Mark and Mary in that order. Its callback returns
true after four visits to stop early. Destroying the tree releases
all seven nodes even though the walk visited only four.

The historical code relied on RSI retaining the lookup key across a
call. The maintained version reloads Fred explicitly and exits 1 if
the lookup fails. Tests check the lookup, seven nodes, a balanced
height of three or four, and the exact four output pairs.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE directly against GLib 2
and libc. All fixtures are embedded. No display is needed.

```sh
make
./build/release/tree
make debug
make -j4 test-all
valgrind --leak-check=full ./build/debug/tree
```

The archive's strip option is available as `make strip`, which builds the
stripped release separately from DWARF. Native Python 3 tests passed
five runs per mode with immediate symbol binding and fatal GLib warnings.
Memcheck reported zero errors and zero definitely lost bytes in debug.
Some library allocations remained reachable at exit.

## Sources

The [original reference](https://github.com/steshaw/gtk-examples) is
credited by `nasm-archive/examples/gimp-toolkit/glib2.0/tree.asm`.
Its directory Makefile also links GTK and GDK, which this example never
calls. The review version is
`nasm-review/examples/gimp-toolkit/glib2.0/tree.s`.
The maintained version follows the PIE addressing and reduced dependency
set of `x86_64_consolidated/glib/tree/tree.s`.
