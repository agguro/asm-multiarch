# Show or hide a GTK window title

A focusable “Show title” check button starts checked at (50, 50)
in a centered 500 × 300 GtkFixed layout. The first click clears
“GtkCheckButton” and the second restores it. The clicked callback
receives the parent as user data. Saving it on the stack keeps the
call to gtk_toggle_button_get_active aligned and avoids global state.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject,
GdkPixbuf and libc. Debug creates DWARF and a listing. Release is stripped.

```sh
make
make BUILD_MODE=debug
make -j4 test-all
```

The [Python test](../../../tests/gui/window.py) uses Xvfb, xauth,
xdotool, xprop and libX11. Both modes passed initialization failure
without a display and private X checks of the initial title, geometry,
40 × 39 icon, both title changes and clean WM_DELETE_WINDOW exit.

Roberto Aguas Guerreiro [agguro] supplied the original source and
Makefile in `x86_64/examples/gui/gtk3/gtkcheckbutton`. The staging
version is `x86_64_consolidated/gui/gtkcheckbutton/gtkcheckbutton.s`.
The [shared PNG decoder](../../../include/macros/gtk_logo.inc) finishes
the stream before applying the [embedded icon](../gtk3/resources/pictures/logo.png).
