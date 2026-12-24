# GLib list on AArch64

Build a singly linked list, look up four names, reverse it and sort both ways.

The original sequence is Amy, Joe, Fred, Mary, Susie, Frank, Wilma and Zoe.
The sorted insertions work with this unsorted middle because Amy and Zoe
are extrema. Only Mary and Fred match by pointer identity. Keep each new
head, index with g_slist_nth, and swap the comparator arguments with XOR
for descending order. The fixture uses eight fixed slots to test call
arguments, comparison callbacks and output. It cannot verify node ownership
or head relocation by GLib.

The [x86_64 example](../../../../x86_64/examples/glib/list/README.md)
and `nasm-archive/examples/gimp-toolkit/glib2.0/list.asm` credit
[gtk-examples](https://github.com/steshaw/gtk-examples). The Armv8-A
AAPCS64 program only calls GLib and libc. No display is needed.

Use GNU cross binutils, target glibc and QEMU with `make test-all`.
The default build links a private assembly test double. Five runs per
mode check observable output with immediate binding and a temporary HOME.
Run `make strip` for a separate stripped release file.

For the real library use `make CONFIG=system test-all`, then
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/system/list`.
System linking failed here because target libglib-2.0.so.0 was unavailable.
Real GLib execution and native memory profiling remain untested.
