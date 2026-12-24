# Increment and decrement a shared GTK counter

Two buttons change a signed 64-bit counter initially shown as zero.
The upper button adds one and the lower button subtracts one. Both
callbacks receive the label as user data. The shared formatter uses
snprintf with %ld so the full quadword is displayed. The original
%d read only the low 32 bits. Arithmetic wraps modulo 2⁶⁴.

## Build and verification

Run from this directory to load the optional [logo](../gtk3/resources/pictures/logo.png).
Use Linux AMD64, GNU make, binutils, GTK 3, GObject, GdkPixbuf and libc.

```sh
make
make BUILD_MODE=debug
make -j4 test-all
```

Debug creates DWARF and a listing. Release is stripped.
The [Python test](../../../tests/gui/window.py) uses Xvfb, xauth,
xdotool, xprop and libX11. Both modes passed startup failure without a
display and private X checks of the centered 250 × 150 window, title,
40 × 39 icon and clean close. Four clicks (+, −, −, +) produced three
distinct label images and restored the initial display twice. The
pixel comparison checks transitions without recognizing the digits.

Roberto Aguas Guerreiro [agguro] supplied the original source and
Makefile in `x86_64/examples/gui/gtk3/inc-dec`. The staging version
is `x86_64_consolidated/gui/inc-dec/inc-dec.s`. This port initializes
the file loader's optional error argument and releases the pixbuf
after the window takes its reference.
