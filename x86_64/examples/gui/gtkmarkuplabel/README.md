# Centered GtkLabel with Pango markup

The 500 × 300 window contains a single multiline label. The markup
setter parses bold, italic and underline tags, nested styles and a
numeric apostrophe reference. Center justification aligns shorter
lines within the block. The label itself remains centered when resized.
The input is a constant embedded in the binary.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject,
GdkPixbuf and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool, xprop and libX11 to check startup failure
without a display, window title, geometry, icon and clean close.
It checks that two differently sized underlines stay centered and
keep the same offsets from the center after resizing to 600 × 360.
It does not independently identify font weight or slant.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/gtkmarkuplabel`. The staging reference
is `x86_64_consolidated/gui/gtkmarkuplabel/gtkmarkuplabel.s`. The label
retains the original text, markup and blank line.
