# gtkmarkuplabel on AArch64

Center a multiline GTK label with nested markup.

The original GTK 3 subtree example sets the GdkPixbuf logo and passes
the complete text to gtk_label_set_markup. Expect centered lines and
a mixture of italic, bold and underlined text with a decoded apostrophe.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/gtkmarkuplabel/README.md)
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
