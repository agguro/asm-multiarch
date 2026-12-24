# gtk3-window on AArch64

Create a GtkApplication and activate a window from a separate object.

The original nasm-archive/support/Examples/Builds/automake/gtk3_window
build has two objects. The mainWindow callback receives a borrowed
application and creates a 200 by 200 window. Closing it returns the
GIO run status after releasing the application. GUI tests use a private
D-Bus session.

Use make no-debug for direct release and make automake-objects for an
out-of-tree autoreconf and DWARF assembly without linking. The direct and
Automake text bytes matched for each object. With target pkg-config
metadata for GLib 2.56 and GTK 3.22 or newer, make automake-test builds
window and window-stripped and checks both. Configuration stopped at
the missing target metadata here.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/gtk3-window/README.md)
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
