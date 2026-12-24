# Fixed GTK button placement

A 290 × 200 window contains three buttons with an 80 × 35 size request.
The GtkFixed container places button1 at (150, 50), button2 at (15, 15)
and button3 at (100, 100). Positions measure from the top left. The
buttons demonstrate layout and have no custom click handlers.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject and libc.

```sh
make
make BUILD_MODE=debug
make -j4 test-all
```

Debug creates DWARF and a listing. Release is stripped.
The [Python test](../../../tests/gui/window.py) uses Xvfb, xauth,
xdotool and libX11. Both modes passed startup failure without a display,
window title and centered geometry checks, and clean WM_DELETE_WINDOW
exit. The test presses and releases each button at its expected center
and checks both redraws inside that button's rectangle.

Roberto Aguas Guerreiro [agguro] supplied the original source and
Makefile in `x86_64/examples/gui/gtk3/gtkfixed`. The staging version
is `x86_64_consolidated/gui/gtkfixed/gtkfixed.s`. This example keeps
the insertion order, coordinates and size requests and shares the
[GTK initialization and event loop](../../../include/macros/gtk_window.inc).
