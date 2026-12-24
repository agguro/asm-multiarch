# gtkiconview on AArch64

Scale four embedded PNGs into a scrollable distribution grid.

The original GTK 3 subtree example displays Debian, Mint, Fedora and
Arch in order. GdkPixbuf scales each to 48 by 48. A 32-byte GtkTreeIter
and 24-byte GValue hold the row and its current field. The model copies
each value before cleanup. Image errors exit 1. Object checks locate all
five PNGs, including the window icon. GUI checks navigate the four items.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/gtkiconview/README.md)
for historical references and asset provenance.
Use `make variants` for default in release and debug with
GNU cross binutils. Objects target Armv8-A Linux AAPCS64. The shared
rules check ELF sections, relocations and disassembly. On this host
target GTK 3 and GObject are missing. Linking failed and GUI tests
remain unrun.

With the target libraries and loader in SYSROOT, run `make gui-test`
for one selection under QEMU user mode. The shared Python harness uses
a disposable HOME, Xvfb, xauth, xdotool, xprop and host Xlib. It also
checks initialization without DISPLAY. Use `make link` to require a
complete executable without opening a display.
