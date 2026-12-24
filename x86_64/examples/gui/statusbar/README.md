# Toggle a status bar from a menu

Open View and select **View statusbar**. The check item starts active.
Its activate callback reads the current state from the item and shows
or hides the status bar passed as user data. The single message remains
on the stack in context zero while hidden. For a separate demonstration
of pushing messages on each click, see [gtkstatusbar](../gtkstatusbar/README.md).

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject,
GdkPixbuf and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing. Launch
`build/release/statusbar` from this directory so the optional window
icon resolves at `../gtk3/resources/pictures/logo.png`.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool, xprop and libX11. It checks startup failure
without a display, window title, centered 250 × 200 geometry, icon and
clean close. It opens View by mouse and activates the item by keyboard
twice. The painted status area becomes blank and returns pixel for pixel.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/statusbar`. The staging reference is
`x86_64_consolidated/gui/statusbar/statusbar.s`. The relative icon path
follows the maintained directory layout. GTK retains its own reference
when the program releases the loaded pixbuf.
