# Choose a label foreground color

The toolbar button opens a transient GtkColorSelectionDialog. Choose
a color and accept to change the demonstration label. Cancel leaves it
alone. The callback receives the label as user data and finds the
parent window through the tool button. It keeps a GdkColor on its own
stack and calls gtk_widget_modify_fg for the normal state only on OK.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/colorselection`. The staging reference
is `x86_64_consolidated/gui/colorselection/colorselection.s`. The
maintained example keeps the legacy GTK 3 color APIs and explicitly
returns zero after normal closure.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject and
libc. Run `make` for stripped release or `make BUILD_MODE=debug` for
DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool and libX11. It checks startup failure without
a display, centered 500 × 200 geometry and clean close. It opens Select
Color twice, picks a color and confirms dismissal. Escape preserves
the original sample pixel for pixel. Return produces a changed sample
with red-dominant pixels.
