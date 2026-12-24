# GLib tree on AArch64

Look up Fred, report tree statistics and stop traversal after four sorted nodes.

Expect Loud, seven nodes, a height of three or four, then Fred, John,
Mark and Mary. The fixture orders seven pairs via the supplied strcmp
callback, clears the volatile key register on lookup and checks early
termination through the observed output. Its height of three is synthetic.
Real balancing and node destruction remain unverified.

The [x86_64 example](../../../../x86_64/examples/glib/tree/README.md)
and `nasm-archive/examples/gimp-toolkit/glib2.0/tree.asm` credit
[gtk-examples](https://github.com/steshaw/gtk-examples). The Armv8-A
AAPCS64 program only calls GLib and libc. No display is needed.

Use GNU cross binutils, target glibc and QEMU with `make test-all`.
The default build links a private assembly test double. Five runs per
mode check observable output with immediate binding and a temporary HOME.
Run `make strip` for a separate stripped release file.

For the real library use `make CONFIG=system test-all`, then
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/system/tree`.
System linking failed here because target libglib-2.0.so.0 was unavailable.
Real GLib execution and native memory profiling remain untested.
