# A repeating GLib timeout

Check **toggle timer** to change the title immediately to `timer active`.
Each subsequent tick prints that line. Unchecking changes the title to
`timer inactive` and silences the output.

One g_timeout_add source runs at a requested 1000 ms interval. The tick
callback reads the checkbox and returns true even while inactive. Toggling
therefore leaves the existing schedule running. The first active tick can
arrive less than a second after checking the box. Main loop delays may
also delay a tick.

The original source and Makefile are in `x86_64/examples/gui/gtk3/timer`.
The staging reference is `x86_64_consolidated/gui/timer/timer.s`.
The maintained version passes the checkbox directly to the timeout and
the window to the clicked callback as user data.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GLib,
GObject and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool and libX11. It checks startup failure without
a display, centered 250 × 150 geometry, title transitions and clean close.
It observed 1.2 seconds of initial silence, two exact output lines,
another 1.2 seconds of silence while unchecked and a line after restart.
