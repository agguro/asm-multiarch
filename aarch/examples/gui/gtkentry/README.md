# gtkentry on AArch64

Mirror entry edits in a live preview label.

The original GTK 3 subtree example uses a GdkPixbuf logo and two boxes.
Only the text entry expands. Its changed signal copies borrowed text
into the preview immediately. The OK button demonstrates layout.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/gtkentry/README.md)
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
