# disconncallback on AArch64

Connect and disconnect a click handler by its full 64-bit ID.

The original GTK 3 example starts with Connect selected. Each Click
prints one line via GLib. Disable Connect to silence the button and
re-enable it to restore one callback. A zero ID marks disconnection.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/disconncallback/README.md)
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
