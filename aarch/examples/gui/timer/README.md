# timer on AArch64

Gate one repeating GLib timeout with a checkbox.

The original GTK 3 subtree example sets a one-second interval. Toggling
the checkbox updates the title immediately. Each tick prints only when
checked and returns true to keep the timer. A QEMU probe verified both
callbacks with synthetic state changes. Real scheduling remains untested.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/timer/README.md)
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
