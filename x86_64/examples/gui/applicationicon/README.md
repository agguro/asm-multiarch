# Load a GTK window icon from a file

Run from this directory. The default [logo](../gtk3/resources/pictures/logo.png)
is read at runtime. The first path left after GTK processes its arguments
overrides it. Missing and invalid files print the historical warning to
stdout and leave the window usable. A normal close exits 0. Failure to
initialize GTK exits 1.

```sh
make
make BUILD_MODE=debug
make -j4 test-all
```

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GLib, GObject
and libc. Debug creates DWARF and a listing. Release is stripped.
The [Python test](../../../tests/gui/window.py) uses Xvfb, xauth,
xdotool, xprop and libX11. Both modes passed startup failure without a
display and three private launches with a valid default PNG, missing
path and invalid data. Checks cover the title, X11 class, centered
230 × 150 geometry, 40 × 39 icon on success, exact warnings on failure,
and clean WM_DELETE_WINDOW exit.

Roberto Aguas Guerreiro [agguro] supplied the ZetCode-derived source
and Makefile in `x86_64/examples/gui/gtk3/applicationicon`.
The original embedded a host-specific filename. The translation in
`x86_64_consolidated/gui/applicationicon/applicationicon.s` used a
staging-relative path. This version uses the maintained relative path
and releases each returned GError after a failed load.
