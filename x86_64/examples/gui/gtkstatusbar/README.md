# Push button messages onto a GtkStatusbar

The centered 280 × 150 window places OK and APPLY in a GtkFixed above
a status bar. Each click formats `Button %s clicked` using the button
label and pushes it under the same `click_context` ID. Messages stack
until the widget is destroyed. The newest one is visible. LANG is set
to C in this process before GTK initialization.

## Callback ABI

The clicked signal supplies a button and no additional signal parameters.
The connected user data therefore follows the button immediately in RSI.
The original and staging callbacks read RDX, which is unspecified here.
The maintained callback saves RSI across calls, uses a 256-byte stack
buffer, checks snprintf's result and passes a 32-bit context ID.
The program explicitly returns status zero after normal closure.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject,
GdkPixbuf and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool, xprop and libX11. It checks startup failure
without a display, window title, geometry, icon and clean close.
Clicks on OK, APPLY and OK produce two distinct status regions differing
from the blank initial bar. The second message changes more pixels and
the third matches the first. The test does not read the literal text.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/gtkstatusbar`. The staging reference
is `x86_64_consolidated/gui/gtkstatusbar/gtkstatusbar.s`.
