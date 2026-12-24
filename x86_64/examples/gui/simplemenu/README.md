# A File menu with one Quit item

Open File and select Quit, or close the window. Both activate and
destroy invoke gtk_main_quit. The single GTK main loop returns and the
program exits with status zero. The [menu setup](../../../include/macros/gtk_menu.inc)
also serves [statusbar](../statusbar/README.md), which connects a check
item to its own visibility callback.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject,
GdkPixbuf and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing. Launch
`build/release/simplemenu` from this directory so the optional window
icon resolves at `../gtk3/resources/pictures/logo.png`.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool, xprop and libX11. It checks startup failure
without a display, window title, centered 250 × 200 geometry and icon.
Separate runs close the window by WM_DELETE_WINDOW and by opening File
with the mouse and selecting Quit with Down and Return.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/simplemenu`. The staging reference is
`x86_64_consolidated/gui/simplemenu/simplemenu.s`. The relative icon path
follows the maintained directory layout.
