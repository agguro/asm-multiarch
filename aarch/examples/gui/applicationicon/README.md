# applicationicon on AArch64

Load a file icon and keep the window usable after errors.

Run from this directory for the shared logo. The first path left after
GTK parses its options overrides the default. Missing or invalid images
cause a warning on stdout. GLib releases the error. Tests cover these
paths, X11 class and icon dimensions for the GTK 3 subtree example.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/applicationicon/README.md)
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
