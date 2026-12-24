# Stock image menu items and keyboard shortcuts

Alt+F opens File through its mnemonic. The menu contains the GTK 3
stock New and Open items, a separator and Quit. New and Open demonstrate
stock items and have no file handlers. The toolkit settings control
whether menu images appear. The example also binds Ctrl+Q directly to
Quit through the window's accelerator group.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject,
GdkPixbuf and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing. Launch
`build/release/imagemenu` from this directory so the optional window
icon resolves at `../gtk3/resources/pictures/logo.png`.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool, xprop and libX11. It checks startup failure
without a display, window title, centered 250 × 200 geometry and icon.
Three separate launches verify clean exits by WM_DELETE_WINDOW,
Alt+F then End and Return, and Ctrl+Q.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/imagemenu`. The staging reference is
`x86_64_consolidated/gui/imagemenu/imagemenu.s`. The maintained
[menu helper](../../../include/macros/gtk_menu.inc) accepts the mnemonic
constructor for this example and adjusts the relative icon path.
