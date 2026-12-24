# fontselection on AArch64

Apply a font selection with or without closing the dialog.

The original GTK 3 toolbar opens a transient font selector. Provide the
legacy Apply button when absent. Apply refreshes the sample and loops.
OK refreshes and closes. Cancel closes without another update. GLib frees
the font name and Pango releases the parsed description.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/fontselection/README.md)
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
