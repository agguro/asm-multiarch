# gtkframe on AArch64

Compare four frame shadows in a homogeneous GTK table.

The original GTK 3 subtree example labels a frame Shadow In while
setting NONE. FIRST=none retains that pairing. The default FIRST=in
uses IN. Both selections set a GdkPixbuf logo and read back each shadow
property because different styles can look identical under a theme.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/gtkframe/README.md)
for historical references and asset provenance.
Use `make variants` for FIRST=in, FIRST=none in release and debug with
GNU cross binutils. Objects target Armv8-A Linux AAPCS64. The shared
rules check ELF sections, relocations and disassembly. On this host
target GTK 3 and GObject are missing. Linking failed and GUI tests
remain unrun.

With the target libraries and loader in SYSROOT, run `make gui-test`
for one selection under QEMU user mode. The shared Python harness uses
a disposable HOME, Xvfb, xauth, xdotool, xprop and host Xlib. It also
checks initialization without DISPLAY. Use `make link` to require a
complete executable without opening a display.
