# Draw a square and a greeting with Xlib

The program opens the default display and maps a 100 × 100 white window
at (10, 10) with a one-pixel black border. Each Expose draws a 10 × 10
square at (20, 20) and Hello, World! at baseline (10, 50). Press any
key with the window focused to close the display and exit zero. Failure
to open the display now exits one. The added title is X11 Hello.

## Xlib layout on AMD64

The historical example illustrates the field accesses behind Xlib
macros. Its packed XDisplay declaration omitted alignment and overwrote
a correct read at 0xe0 with a read at the wrong offset. Here the default
screen index at 224 selects a 128-byte Screen in the array at offset 232.
The root, default graphics context, white pixel and black pixel are at
16, 72, 88 and 96 within that Screen. XEvent reserves 24 longs.
These offsets depend on the Linux AMD64 Xlib ABI. For portable programs
use Xlib accessors. The graphics context belongs to the display.

The initial stack remains aligned across Xlib calls. XCreateSimpleWindow
takes three stack arguments plus alignment padding. The two drawing
calls reuse a padded slot for their seventh argument.

## Build and verification

GNU make, binutils and libX11.so.6 suffice for the direct PIE build.
Use `make` for stripped release or `make BUILD_MODE=debug` for DWARF
and a listing. Run `make -j4 test-all` for both.

The [Python test](../../../tests/gui/x11hello.py) uses Xvfb, xauth,
xdotool and libX11. It passed without DISPLAY (status 1) and on virtual
screens 0 and 1. It checks title, dimensions, the square and text ink,
clears the client area, requests Expose, compares the restored black
pixels and verifies clean keyboard exit. It does not transcribe glyphs.

The NASM sources in `nasm-archive/examples/X11` and
`x86_64/examples/gui/X11/x11hello` match byte for byte. The archive
Makefile builds both X11 examples. The subtree adds release and debug
modes. GNU-as references are `nasm-review/examples/X11/x11hello.s` and
`x86_64_consolidated/gui/x11hello/x11hello.s`. The maintained link keeps
the staging PIE and direct Xlib dependency.
