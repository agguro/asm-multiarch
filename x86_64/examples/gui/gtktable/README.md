# GtkTable keypad

The 250 × 180 window demonstrates equal-sized cells in a four-by-four
table with a five-pixel border and two-pixel gaps. Each button has a
single character. There are no arithmetic handlers.

```text
789/
456*
123-
0.=+
```

Dividing the index by four gives the row in RAX and column in RDX.
The right and bottom bounds are exclusive. All six arguments to
`gtk_table_attach_defaults` fit in registers under the AMD64 SysV ABI.
GTK copies the label, so the loop reuses a two-byte buffer with a
permanent NUL. The program sets LANG=C in its own environment.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject and libc.
Run `make` for stripped release or `make BUILD_MODE=debug` for DWARF
and a listing. Run `make -j4 test-all` to check both.

The [Python test](../../../tests/gui/window.py) uses Xvfb, xauth,
xdotool and libX11. Both modes passed startup failure without a display,
window title and geometry checks, press and release redraws at all four
corners, and clean WM_DELETE_WINDOW exit. It does not read button text.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/gtktable`. The staging reference is
`x86_64_consolidated/gui/gtktable/gtktable.s`.
