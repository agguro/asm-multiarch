# msgdialogs on AArch64

Open four message types from a two-by-two button table.

The original GTK 3 subtree example displays information, warning,
question and error dialogs. The question uses Yes and No. Each response
closes its dialog and leaves the parent open. The table call passes
eight register arguments plus two stack slots for padding.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/msgdialogs/README.md)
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
