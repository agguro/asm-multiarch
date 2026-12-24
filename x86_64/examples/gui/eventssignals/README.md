# A button signal and a window signal

Activate **Click** with the mouse or press Space when the button has
focus. Both inputs produce the clicked signal and print one line
containing `Clicked`. The button remains connected until the window
is destroyed. The destroy signal ends the GTK main loop.

The centered 230 × 150 window places the button at (50, 50) with an
80 × 35 size request. The print callback clears EAX before tail-calling
the variadic g_print function because it passes no vector arguments.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GLib,
GObject and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool and libX11. It checks startup failure without
a display, window title, geometry and clean close. One mouse click and
one Space activation produced exactly two newline-terminated messages.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/eventssignals`. The staging reference
is `x86_64_consolidated/gui/eventssignals/eventssignals.s`.
