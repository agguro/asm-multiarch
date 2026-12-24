# centeredwindow on AArch64

Request a centered 230 by 150 window before mapping.

The original GTK 3 subtree example forwards Linux arguments to GTK.
The destroy signal ends the event loop. The private display check allows
one pixel of rounding and verifies a clean exit on WM_DELETE_WINDOW.
Desktop window managers may override placement.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/centeredwindow/README.md)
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
