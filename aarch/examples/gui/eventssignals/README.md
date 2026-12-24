# eventssignals on AArch64

Print one line per button activation.

The original GTK 3 example places an 80 by 35 button at (50, 50)
using GtkFixed. The clicked callback passes the literal Clicked and
a newline to GLib. Closing the window ends the main loop.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/eventssignals/README.md)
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
