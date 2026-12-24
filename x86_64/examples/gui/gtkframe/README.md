# Four GTK frame shadows

A homogeneous 4 × 4 table leaves an empty border around four labeled
frames. Rows and columns have 10 pixels of spacing. The top-left
frame has two settings. The original used numeric zero (GTK_SHADOW_NONE)
with a “Shadow In” caption. The default uses GTK_SHADOW_IN (1) to
match that caption. The others use OUT, ETCHED_IN and ETCHED_OUT.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject,
GdkPixbuf and libc.

```sh
make FIRST=in
make FIRST=none
make -j4 variants
```

Debug (`BUILD_MODE=debug`) creates DWARF and a listing. Release is
stripped. The executable is under `build/<mode>/<FIRST>/gtkframe`.
The original layout and numeric behavior are available with FIRST=none.

The [Python test](../../../tests/gui/window.py) uses Xvfb, xauth,
xdotool, xprop and libX11. Native tests passed both settings in both
modes and a switch back. GTK expanded the requested 500 × 400 window
to 534 × 400 here. The test allows the table's minimum size, checks
centering and the icon, samples each caption region before and after
resizing, then closes the window. The program also reads back each
shadow property because themes can draw different settings alike.

Roberto Aguas Guerreiro [agguro] supplied the original source and
Makefile in `x86_64/examples/gui/gtk3/gtkframe`. The staging version
is `x86_64_consolidated/gui/gtkframe/gtkframe.s`. This example uses the
[shared PNG decoder](../../../include/macros/gtk_logo.inc) and
[original logo](../gtk3/resources/pictures/logo.png).
