# Display an embedded image and window icon

The two variants decode one PNG through a GdkPixbufLoader. After the
loader closes, the window takes a reference to the pixbuf. A GtkImage
displays the same pixbuf in the center of the 230 × 150 window.

## Build and verification

Use GNU make and binutils with Linux AMD64, GTK 3, GLib, GObject,
GdkPixbuf and libc.

```sh
make VARIANT=subtree
make VARIANT=archive
make -j4 variants historical
```

The subtree executable `build/release/subtree/appiconmemory` accepts
GTK arguments and sets the X11 class to appiconmemory. Its title is
“window with application icon”. The archive executable
`build/release/archive/appiconmem` passes NULL arguments and uses
“agguro”. Select `MODE=debug` for DWARF. Both default to PIE. The
historical target preserves the archive's explicit non-PIE debug link
as `build/historical/appiconmem`.

Native [Python tests](../../../tests/gui/window.py) passed both modes
and variants, a switch back and the historical link. They require
Xvfb, xauth, xdotool, xprop and libX11. Checks include failure without
a display, title, centered geometry, subtree class, 40 × 39 icon,
opaque image pixels matching the icon, and clean WM_DELETE_WINDOW exit.

## Asset and source history

`nasm-archive/projects/agguro/AppIconMemory/appiconmem.asm` refers to
a missing `../Resources/agguro-bol-64-64.png`. The original artwork
could not be tested. The archive variant follows
`nasm-review/projects/agguro/AppIconMemory/appiconmem.s` in using
the [available logo](../gtk3/resources/pictures/logo.png). Its bytes
match nasm-review/pictures/logo.png. The source credits
[ZetCode](http://zetcode.com/gui/gtk2/firstprograms/) and the
[pixbuf loader example](http://stackoverflow.com/questions/14121166/gdk-pixbuf-load-image-from-memory).

Roberto Aguas Guerreiro [agguro] supplied the ZetCode-derived GTK 3
subtree version in `x86_64/examples/gui/gtk3/appiconmemory`. Staging
in `x86_64_consolidated/gui/appiconmemory` retained that version.
