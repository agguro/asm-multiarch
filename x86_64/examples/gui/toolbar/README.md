# An icon-only GTK toolbar

The centered 250 × 200 window contains New, Open, Save, a separator
and Quit. Only Quit has an action. The other tools illustrate stock
buttons without opening or changing files. The toolbar has a two-pixel
border and five pixels of packing padding. Inserting each item at
position −1 appends it in source order.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject,
GdkPixbuf and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing. Launch
`build/release/toolbar` from this directory so the optional window
icon resolves at `../gtk3/resources/pictures/logo.png`.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool, xprop and libX11. It checks startup failure
without a display, window title, geometry and icon. One launch exits
through WM_DELETE_WINDOW. Another uses Home and three Right keys to
reach Quit, then Space to activate it.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/toolbar`. The staging reference is
`x86_64_consolidated/gui/toolbar/toolbar.s`. The shared
[window setup](../../../include/macros/gtk_menu.inc) loads the logo
from its maintained relative path and creates the vertical box.
