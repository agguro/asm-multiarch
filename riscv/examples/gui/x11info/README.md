# x11info on RISC-V 64

Report the selected display, width, height, descriptor and root depth.

The source credits Brian Hammond's connect.c, 2/9/96. Pass NULL to
XDisplayName and close the display before exiting through libc.
Synthetic depths 1, 16 and 24 cover both report formats, including
the extra monochrome newline. The optional native make callgrind
target needs a RISC-V 64 host and remains unrun.

From nasm-archive/examples/X11/x11info.asm and
[the maintained example](../../../../x86_64/examples/gui/x11info/README.md).
The [field offsets](../../../include/macros/xlib.inc) assume the Linux
LP64 layout of Xlib.h. The default screen number at byte 224 indexes
128-byte Screen records through the pointer at byte 232. Use accessors
in portable Xlib programs.

Use GNU cross binutils and target glibc with `make test-all` for stripped
release and DWARF RV64GC PIEs. QEMU used a private assembly double
with two synthetic screens and no sockets. Target libX11.so.6 was
unavailable. The system link failed and real X11 interaction remains
untested. With that dependency run `make CONFIG=system test-all` for
a private two-screen Xvfb session with xauth. Display open failure exits 1.
