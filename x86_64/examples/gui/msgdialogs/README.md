# Four GTK message dialogs

A homogeneous table contains Info, Warning, Question and Error. Each
clicked callback creates a message dialog, runs it and destroys it
after dismissal. Question offers Yes and No. Both responses simply
return to the parent. The other three dialogs have OK buttons.
The messages are static examples and no download or file access occurs.

The 220 × 150 size request can grow for the longest label. The table
uses GTK_FILL in each direction without GTK_EXPAND. The first six
arguments to gtk_table_attach use registers. The two attachment flags
and two three-pixel padding values occupy four stack slots. The dialog
constructor receives a constant %s format and a separate message.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with GTK 3, GObject and
libc. Run `make` for stripped release or `make BUILD_MODE=debug` for
DWARF and a listing.

`make -j4 test-all` passed both modes. The [Python test](../../../tests/gui/window.py)
uses Xvfb, xauth, xdotool and libX11. It checks startup failure without
a display, parent geometry and clean close. It opens each dialog by
mouse, verifies the child's PID and title, sends Escape and confirms
that the dialog disappears. It does not inspect message body text.

The original source and Makefile by Roberto Aguas Guerreiro [agguro]
are in `x86_64/examples/gui/gtk3/msgdialogs`. The staging reference is
`x86_64_consolidated/gui/msgdialogs/msgdialogs.s`.
