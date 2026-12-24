# Keep two GTK buttons at the bottom right

The outer GtkAlignment uses (0, 1, 1, 0) to fill the available width
at the bottom. Its child alignment uses (1, 0, 0, 0) to place a
natural-size horizontal row at the right. GTK receives four single
precision arguments in XMM0 through XMM3. The row contains OK and
Close buttons with a five-pixel gap. Like the original, this layout
example assigns no click action to either button.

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
the title and initial centered 300 × 250 geometry, and a clean window
manager close. It checks both button regions for press and release
redraws, resizes the window to 400 × 300, and checks both buttons
again at coordinates shifted by 100 pixels right and 50 down.

Roberto Aguas Guerreiro [agguro] supplied the original source and
Makefile in `x86_64/examples/gui/gtk3/gtkalignment`. The staging
version is `x86_64_consolidated/gui/gtkalignment/gtkalignment.s`.
The maintained version keeps the nested alignment widgets, vertical
box, horizontal row and 70 × 30 button size requests.
