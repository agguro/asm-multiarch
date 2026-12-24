# gtkvbox on AArch64

Set the window title from any of five buttons.

The original GTK 3 subtree example packs Settings through Debts in
a vertical box. Each button expands and fills its share of the height.
A shared callback copies the clicked label into the title.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/gtkvbox/README.md)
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
