# Undo and Redo sensitivity

The counter starts at two. Undo subtracts one and Redo adds one. Undo
becomes insensitive at zero and Redo at five. This demonstrates toolbar
state with a counter. There is no document or edit history.

The buttons have widget names `undo` and `redo`. Both clicked signals
use the same callback, with the opposite button as user data. The
callback compares the emitting widget's name with `undo` and puts the
two pointers in a consistent order before updating both sensitivities.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject,
GdkPixbuf and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing. Launch
`build/release/undoredo` from this directory so the optional window
icon resolves at `../gtk3/resources/pictures/logo.png`.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool, xprop and libX11. It checks startup failure
without a display, window title, centered 250 × 200 geometry and icon.
It checks both disabled button regions after reaching each limit and
attempting another step. A click in the opposite direction restores
the initial appearance. Separate runs verify WM close and keyboard Quit.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/undoredo`. The staging reference is
`x86_64_consolidated/gui/undoredo/undoredo.s`.
