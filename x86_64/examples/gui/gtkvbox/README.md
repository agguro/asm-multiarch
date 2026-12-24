# Change the title from a vertical row of GTK buttons

Each of the five buttons shares the available height in a vertical
GtkBox. The pack_button macro also installs a common clicked callback.
It retrieves the selected button's label and passes it to the window
title setter. The callback saves its window argument with one push,
which also aligns the stack before calling GTK.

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
the initial GtkVBox title, centered 230 × 250 geometry and clean close.
The test clicks each row and requires the exact titles Settings,
Accounts, Loans, Cash and Debts in sequence.

Roberto Aguas Guerreiro [agguro] supplied the original source and
Makefile in `x86_64/examples/gui/gtk3/gtkvbox`. The staging version
is `x86_64_consolidated/gui/gtkvbox/gtkvbox.s`. This version keeps
the NASM example's packing macro in GNU as syntax and avoids the
extra push that misaligned the original label getter call.
