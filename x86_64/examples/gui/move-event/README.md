# Show configure events in the window title

Move or resize the centered 500 × 300 window. On X11 the title changes
from Simple to the left, top, width and height in each configure event.
The callback returns false so normal GTK event handling continues.

The Linux AMD64 GdkEventConfigure structure has four signed 32-bit
geometry fields starting at byte 20. The window pointer is eight-byte
aligned and three bytes of padding follow the send_event flag. The
bounded snprintf call takes seven integer arguments. Height goes on
the stack, followed by alignment padding and the 128-byte title buffer.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/move-event`. The staging reference is
`x86_64_consolidated/gui/move-event/move-event.s`. The original comment
identifies bit 1 as GDK_STRUCTURE_MASK. GDK defines bit 1 as exposure
and bit 15 as structure. The example requests both.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject and
libc. Run `make` for stripped release or `make BUILD_MODE=debug` for
DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool and libX11. It checks startup failure without
a display, initial geometry and clean close. It compares all four title
fields after moving to (45, 70), resizing to 420 × 265 and moving again
to (93, 18).
