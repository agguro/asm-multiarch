# Display a GTK combo box selection

Select Ubuntu, Mandriva, Fedora, Mint, Gentoo or Debian. The label
beneath the selector replaces “here comes your choice” with the selected
name. The changed callback receives the label as user data. After GTK
copies the selected text into the label, the callback frees the string
returned by gtk_combo_box_text_get_active_text. No selection leaves
the previous label intact.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GLib,
GObject, GdkPixbuf and libc.

```sh
make
make BUILD_MODE=debug
make -j4 test-all
```

Debug creates DWARF and a listing. Release is stripped.
The [Python test](../../../tests/gui/window.py) uses Xvfb, xauth,
xdotool, xprop and libX11. Both modes passed startup failure without a
display and private X checks of the centered 500 × 300 window, title,
40 × 39 icon and clean close. Home and five Down presses produce six
distinct label images, all different from the placeholder. A final Home
restores the first image. This checks redraws without recognizing text.

Roberto Aguas Guerreiro [agguro] supplied the original source and
Makefile in `x86_64/examples/gui/gtk3/gtkcombobox`. The staging version
is `x86_64_consolidated/gui/gtkcombobox/gtkcombobox.s`. This port keeps
the fixed positioning, uses the [shared PNG decoder](../../../include/macros/gtk_logo.inc)
and keeps callback temporaries local to each invocation.
