# undoredo on AArch64

Enable Undo and Redo according to a counter from zero to five.

The original GTK 3 subtree example starts at two. Each clicked signal
receives the opposite widget as user data. Disable Undo at zero and
Redo at five. Run from this directory for the optional GdkPixbuf logo.
A QEMU callback probe checked the count and both sensitivity flags for
ten synthetic activations including both limits and the return to two.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/undoredo/README.md)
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
