# Pointer crossing and CSS

Move the pointer onto Button in the centered 230 × 150 window. The
enter callback sets an opaque red prelight foreground and adds a CSS
provider to the default screen at user priority. Leaving removes that
provider. Both callbacks return false so GTK can process the event.
The program keeps its own reference to the provider for its lifetime.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/entersignal`. The staging reference is
`x86_64_consolidated/gui/entersignal/entersignal.s`. The maintained rule
uses the GTK 3.20+ CSS node name `window` in place of the older
`GtkWindow` selector. The foreground override still uses GdkRGBA with
four doubles and GTK_STATE_FLAG_PRELIGHT.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GDK, GObject
and libc. Run `make` for stripped release or `make BUILD_MODE=debug`
for DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool and libX11. It checks startup failure without
a display, title, geometry and clean close. Two pointer crossings into
the button turn a 40 × 40 background sample pure red. Both exits restore
the exact original color. The test does not measure glyph color.
