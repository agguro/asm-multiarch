# Apply a font to a demonstration label

The toolbar opens a transient GtkFontSelectionDialog. Apply updates
the sample and keeps the dialog open. OK updates it and closes the
dialog. Cancel discards further changes while retaining earlier Apply
operations. The callback converts the selected name to a Pango font
description, updates the label, queues a redraw and frees both allocations.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/fontselection`. The staging reference
is `x86_64_consolidated/gui/fontselection/fontselection.s`. Both versions
call gtk_window_set_modal without supplying the boolean argument. This
example explicitly enables modality. It shows the Apply button or adds
it when absent so the original Apply response loop is accessible.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GLib,
GObject, Pango and libc. Run `make` for stripped release or
`make BUILD_MODE=debug` for DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool and libX11. It checks startup failure without
a display, centered 500 × 200 geometry and clean close. Escape leaves
the sample unchanged. Selecting the last family and clicking Apply
keeps the dialog open and changes the sample after dismissal. Selecting
the first family and pressing Return changes it again. The test assumes
visually distinct first and last installed families.
