# GtkButton and an embedded icon

This GTK 3 demonstration opens a centered 500 × 300 window titled
“GtkButton”. A GtkFixed container places an 80 × 35 Quit button at
(50, 50). Clicking it destroys the window through a swapped signal
connection. Both Quit and a window-manager close end the same main loop.

## Build and verification

Use Linux AMD64, GNU make, binutils, GTK 3, GObject, GdkPixbuf and libc.

```sh
make
make BUILD_MODE=debug
make -j4 test-all
```

The stripped release is `build/release/gtkbutton`. Debug includes DWARF
and a listing. The [Python test](../../../tests/gui/window.py) uses
Xvfb, xauth, xdotool, xprop and libX11. Both modes passed startup
failure without a display and two private X launches. The test checks
the visible title, 500 × 300 centered geometry, 40 × 39 icon, a click
at (90, 67) and a separate WM_DELETE_WINDOW interaction. Both paths
exited successfully without application output.

## History

Roberto Aguas Guerreiro [agguro] supplied the original
`x86_64/examples/gui/gtk3/gtkbutton/gtkbutton.asm` and Makefile.
The [original PNG](../gtk3/resources/pictures/logo.png) matches the
staging asset used by `x86_64_consolidated/gui/gtkbutton/gtkbutton.s`.
The [decoder](../../../include/macros/gtk_logo.inc) embeds it at
assembly time. The historical code retrieved the pixbuf before
closing the loader. Finishing the stream first lets the decoder process
small images. The loader is released once GTK holds the image.
