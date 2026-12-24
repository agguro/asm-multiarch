# x11hello on RISC-V 64

Draw a square and greeting on each exposure and quit on a key press.

Expect a 100 by 100 window at (10, 10). XCreateSimpleWindow receives
the background pixel on the stack. The graphics context belongs to
the display. A 192-byte XEvent holds each event. The fixture checks
arguments and redraw order for two exposures separated by MapNotify.
The optional GUI test requires xdotool and host Xlib to compare pixels
and request a redraw before sending a key.

From nasm-archive/examples/X11/x11hello.asm and
[the maintained example](../../../../x86_64/examples/gui/x11hello/README.md).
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
