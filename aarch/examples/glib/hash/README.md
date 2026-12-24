# GLib hash on AArch64

Insert ten pairs using pointer keys and print the seven remaining entries.

All four Renato keys share one address. Expect Stubby toes as its final value. The fixture scans ten slots by pointer identity and visits them backwards. The test compares complete mappings and distinct full-width addresses independently of traversal order.

The [x86_64 example](../../../../x86_64/examples/glib/hash/README.md)
and `nasm-archive/examples/gimp-toolkit/glib2.0/hash.asm` credit
[gtk-examples](https://github.com/steshaw/gtk-examples). The Armv8-A
AAPCS64 program only calls GLib and libc. No display is needed.

Use GNU cross binutils, target glibc and QEMU with `make test-all`.
The default build links a private assembly test double. Five runs per
mode check observable output with immediate binding and a temporary HOME.
Run `make strip` for a separate stripped release file.

For the real library use `make CONFIG=system test-all`, then
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/system/hash`.
System linking failed here because target libglib-2.0.so.0 was unavailable.
Real GLib execution and native memory profiling remain untested.
