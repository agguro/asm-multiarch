# A horizontal GtkSeparator

A vertical GtkBox holds two wrapping labels and a horizontal rule.
Each child fills its allocation without requesting surplus space.
The box adds one pixel between neighbors. The separator gets another
ten pixels of padding on each side along the vertical packing axis.
A 20-pixel window border surrounds the group.

The centered window requests 200 × 10 and disables resizing. GTK grows
it to fit the labels. Both the explicit line breaks and automatic line
wrapping matter here.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject,
GdkPixbuf and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool, xprop and libX11. It checks startup failure
without a display, window title, centering, icon, a row of painted pixels
spanning the inner width, blank padding, content on both sides and clean
WM_DELETE_WINDOW exit. It does not transcribe the rendered text.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/gtkseparators`. The staging reference
is `x86_64_consolidated/gui/gtkseparators/gtkseparators.s`. The shared
[logo helper](../../../include/macros/gtk_logo.inc) closes the loader
before retrieving the embedded image and releases it after icon setup.
