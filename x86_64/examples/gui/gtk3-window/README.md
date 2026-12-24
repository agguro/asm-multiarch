# GtkApplication with an Automake build

The [entry point](main.s) connects the activate signal of
`org.agguro.gtk3examples` to [mainWindow](mainwindow.s).
This callback receives a borrowed application and user data. It
creates a 200 × 200 window titled “Window”. Closing the last window
ends the event loop. The entry point drops its application reference
and exits with the saved status.

## Reproduce the builds and tests

Use Linux AMD64, GNU make and binutils, GTK 3, GIO, GObject and libc.
The Automake path also uses autoreconf, Automake and pkg-config with
GLib ≥ 2.56 and GTK ≥ 3.22, as in the original configure checks.

```sh
make
make -j4 test-all
make -j4 automake-test
```

The direct executable is `build/release/gtk3-window`. Use `make debug`
for DWARF and `make no-debug` for stripped release. The Automake target
copies its inputs under build, runs autoreconf, configures out of tree
and builds both `window` and `window-stripped` under
`build/automake/release/out`. Both recipes invoke as and ld directly.

The [Python test](../../../tests/gui/window.py) starts a separate
dbus-run-session and Xvfb with xauth for each launch. It checks the
mapped title, PID and size with xdotool, sends WM_DELETE_WINDOW via
libX11 and requires a clean exit with empty application logs. All four
native builds passed with GTK 3.24.38 and GLib 2.74.6.

## History

The original main.asm, mainwindow.asm, Makefile.am, configure.ac and
make.sh are in `nasm-archive/support/Examples/Builds/automake/gtk3_window`.
They credit the [GTK getting started guide](https://developer.gnome.org/gtk3/stable/gtk-getting-started.html#id-1.2.3.5).
The corresponding nasm-review directory contains Intel-syntax GNU as.
The maintained version places startup instructions explicitly in .text,
keeps the two objects and uses the PIE addressing and direct link
dependencies of `x86_64_consolidated/gui/gtk3-window`.
