# GtkEntry with a live preview

Type into the Name field to update the label underneath. GTK passes
the entry and preview label to on_entry_changed. The handler borrows
the current text and gtk_label_set_text copies it. The entry expands
within its row. The original OK button is present for layout only.

## Build and verification

Use Linux AMD64, GNU make, binutils, GTK 3, GObject, GdkPixbuf and libc.

```sh
make
make BUILD_MODE=debug
make -j4 test-all
```

Debug generates DWARF and a listing. Release is stripped.
The [Python test](../../../tests/gui/window.py) uses Xvfb, xauth,
xdotool, xprop and libX11. It checks startup without a display and
then the centered 400 × 150 window, title and 40 × 39 icon. It types
Test, appends 123, removes those three digits and clears the entry.
The test compares pixels in the preview region alone, verifying two
changes, restoration and a blank label. It does not recognize glyphs.
Both native builds passed these checks and clean WM_DELETE_WINDOW exit.

Roberto Aguas Guerreiro [agguro] supplied the original source and
Makefile in `x86_64/examples/gui/gtk3/gtkentry`. The staging version is
`x86_64_consolidated/gui/gtkentry/gtkentry.s`. This port keeps the
live signal connection and replaces the global callback scratch pointer
with a saved stack argument. It uses the [shared PNG decoder](../../../include/macros/gtk_logo.inc)
and [subtree icon](../gtk3/resources/pictures/logo.png).
