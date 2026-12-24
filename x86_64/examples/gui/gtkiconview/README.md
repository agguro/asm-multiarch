# Linux distributions in a GtkIconView

A centered 600 × 400 window contains a scrollable icon view. It lists
Linux Debian 13, Linux Mint LMDE, Fedora and Arch Linux in insertion
order. The window logo and all four PNG files are embedded at assembly
time from `../gtk3/resources/pictures`.

The list store needs two GTypes. GdkPixbuf gets its type at runtime
and the fundamental string type is 64. On Linux AMD64 the row helper
uses a 32-byte GtkTreeIter and a 24-byte GValue. After storing the
image it unsets the value before initializing it again for the caption.

The helper closes the loader before reading its borrowed pixbuf. It
scales to exactly 48 × 48 with bilinear interpolation, including the
rectangular Fedora source. It releases the loader and its own scaled
image reference. The view retains the model. A failed decode or scale
aborts startup with status 1.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject,
GdkPixbuf and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool, xprop and libX11. It checks startup failure
without a display, window title, initial geometry, icon and clean close.
It moves the window to the origin and widens it to 1100 pixels for a
single row. Home and three Right keys produce four distinct selection
displays. Home restores the first. The test does not identify captions.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/gtkiconview`. The staging reference
is `x86_64_consolidated/gui/gtkiconview/gtkiconview.s`. All four
distribution PNGs matched their staging copies byte for byte.
