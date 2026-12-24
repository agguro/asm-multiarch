# Disconnect and reconnect a GTK signal handler

Press **Click** with **Connect** checked to print one line containing
`Clicked`. Clear the checkbox and the same button becomes silent.
Checking it again installs a fresh handler.

The checkbox receives the target button as user data. The example
stores the full 64-bit gulong returned by g_signal_connect_data.
Zero denotes an absent connection. Clearing the ID on disconnection
prevents reuse of a stale ID. The initial connection and subsequent
reconnections share the same assembly routine.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GLib,
GObject and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool and libX11. It checks startup failure without
a display, window title, centered 250 × 150 geometry and clean close.
It checks the output pipe after each of five presses spanning two
disconnect and reconnect cycles. Each enabled press produced exactly
one line and each disabled press produced none.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/disconncallback`. The staging reference
is `x86_64_consolidated/gui/disconncallback/disconncallback.s`.
