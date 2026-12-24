# GLib singly linked list

Append four names, prepend Joe and insert Mary at index two. The
historical sorted insertions use Amy and Zoe, the two extrema. They
work for this fixture even though the middle remains unsorted. For
arbitrary keys, sort first. The initial display reads Amy, Joe, Fred,
Mary, Susie, Frank, Wilma and Zoe.

Look up Mike, Mary, Fred and Tyler by pointer identity. Only Mary and
Fred match. The node addresses use %p to preserve all pointer bits.
Reverse the chain and sort in both directions. The reverse comparator
uses the original XOR swap before calling strcmp. Each operation can
change the head, so the caller saves the returned pointer every time.
Indexed traversal demonstrates g_slist_nth, keeping its index in a
callee-saved register. Repeated traversal takes quadratic time.
Tests check all four displays, misses and distinct match addresses.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE directly against GLib 2
and libc. All fixtures are embedded. No display is needed.

```sh
make
./build/release/list
make debug
make -j4 test-all
valgrind --leak-check=full ./build/debug/list
```

The archive's strip option is available as `make strip`, which builds the
stripped release separately from DWARF. Native Python 3 tests passed
five runs per mode with immediate symbol binding and fatal GLib warnings.
Memcheck reported zero errors and zero definitely lost bytes in debug.
Some library allocations remained reachable at exit.

## Sources

The [original reference](https://github.com/steshaw/gtk-examples) is
credited by `nasm-archive/examples/gimp-toolkit/glib2.0/list.asm`.
Its directory Makefile also links GTK and GDK, which this example never
calls. The review version is
`nasm-review/examples/gimp-toolkit/glib2.0/list.s`.
The maintained version follows the PIE addressing and reduced dependency
set of `x86_64_consolidated/glib/list/list.s`.
