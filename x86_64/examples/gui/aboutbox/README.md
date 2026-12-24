# Two About dialog lifetimes

Click inside the centered 220 × 150 window. Each variant shows a
transient About dialog with its own program name and copyright spelling,
version 1.0 - demo, comments, a website link and an embedded picture.
Dismiss the dialog and click again to compare its lifetime.

| VARIANT | Main window | Dialog |
| --- | --- | --- |
| subtree (default) | About box example with a centered click here label | Create per click and destroy after use |
| archive | click on the window with an empty client area | Create at startup, hide and reuse |

The archive passes NULL arguments to GTK. The subtree forwards argc
and argv. Both close the image loader before accessing its pixbuf and
release it once the destination has taken a reference. The transient
parent is set before running the dialog to avoid mapping it unparented.

## Build and verification

GNU make and binutils link Linux AMD64 programs with GTK 3, GObject,
GdkPixbuf and libc. Run `make` for stripped PIE or `make BUILD_MODE=debug`
for DWARF and a listing. Add `VARIANT=archive` for the reusable dialog.
Outputs are separate under `build/<mode>/<variant>/`.

`make -j4 variants historical` passed both modes, a switch back to
the default and the archive's explicit non-PIE debug link (ELF EXEC).
The [Python test](../../../tests/gui/window.py) uses Xvfb, xauth,
xdotool, xprop and libX11. It verifies startup failure without a display,
window title, geometry, icon size and blank versus painted center.
It opens the dialog twice, checks the title and transient parent,
dismisses with Escape, compares X window IDs for reuse versus recreation
and closes the parent. It never follows the website link.

## Provenance and missing assets

- `nasm-archive/projects/agguro/AboutBox` supplies the original program
  and non-PIE Makefile. Its references are the [ZetCode dialogs example](http://zetcode.com/gui/gtk2/gtkdialogs/)
  and [loading pixbufs from memory](http://stackoverflow.com/questions/14121166/gdk-pixbuf-load-image-from-memory).
- Neither `agguro-bol-64-64.png` nor `agguro-logo-381-138.png` was found
  in the archive. Original artwork remains unverified. The archive build
  follows `nasm-review/projects/agguro/AboutBox/aboutbox.s` using the
  byte-identical shared 40 × 39 logo and a local unchanged copy of
  `nasm-review/pictures/picture.png` named `review-picture.png`.
- Roberto Aguas Guerreiro [agguro] supplied the GTK 3 subtree example
  in `x86_64/examples/gui/gtk3/aboutbox`. Its assets match staging
  under `x86_64_consolidated/common/pictures`. The two 298 × 107
  pictures differ even after decoding. The staging program in
  `x86_64_consolidated/gui/aboutbox` retains the centered label variant.
