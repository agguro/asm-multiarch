# A read-only text view with a sidebar

A fixed-size 300 × 250 window has a top-left label, a blank text view
and four vertically packed buttons. Activate, Help and OK illustrate
layout. Close exits. The text view disables editing and hides the cursor.

The eight-row, four-column GtkTable gives extra space to the text view.
The sidebar uses GTK_SHRINK on both axes. Both padding values and both
attachment flags are passed on the stack after six register arguments.
The title alignment uses four single-precision zeros in XMM0 to XMM3.
Each button requests 75 × 28. The vertical box adds six pixels of
spacing and the last button gets twenty pixels of packing padding.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject and
libc. Run `make` for stripped release or `make BUILD_MODE=debug` for
DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool and libX11. It checks startup failure without
a display, title and centered geometry. The text area stays blank after
clicking and typing. Separate launches verify the sidebar Close button
and WM_DELETE_WINDOW.

The original source and Makefile are in `x86_64/examples/gui/gtk3/windows`.
The staging reference is `x86_64_consolidated/gui/windows/windows.s`.
