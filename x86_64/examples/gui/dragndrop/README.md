# Drag an undecorated GTK window

Press the left mouse button inside the blank 230 × 150 window and drag
to move it. Use the window manager's close shortcut to quit. The example
uses an empty GtkGrid as the title bar and disables decorations.

The button callback filters for a single left press. It reads the
GdkEventButton root coordinates as doubles at AMD64 byte offsets 64
and 72, truncates them to integers and passes them with the original
event time to gtk_window_begin_move_drag. It returns true even for
ignored buttons. A saved register keeps the borrowed event pointer
valid across the call that retrieves the top-level widget.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject and
libc. Run `make` for stripped release or `make BUILD_MODE=debug` for
DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool and libX11. It checks startup failure without
a display, title, initial centering and clean WM close. Dragging with the
right button leaves the position unchanged. The same left drag moves
the window exactly 70 pixels right and 45 down.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/dragndrop`. The staging reference is
`x86_64_consolidated/gui/dragndrop/dragndrop.s`.
