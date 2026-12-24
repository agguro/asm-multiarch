# appiconmemory on AArch64

Reuse an embedded GdkPixbuf for a window icon and its centered image.

VARIANT=subtree forwards GTK options and sets the X11 class through GLib.
VARIANT=archive passes NULL arguments and uses the title agguro.
VARIANT=historical selects the non-PIE archive link. The missing original
artwork in nasm-archive/projects/agguro/AppIconMemory is represented by
the review logo. Object checks compare the 40 by 39 PNG bytes. GUI checks
compare opaque image pixels with the icon in the 230 by 150 window.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/appiconmemory/README.md)
for historical references and asset provenance.
Use `make variants` for subtree, archive, historical in release and debug with
GNU cross binutils. Objects target Armv8-A Linux AAPCS64. The shared
rules check ELF sections, relocations and disassembly. On this host
target GTK 3 and GObject are missing. Linking failed and GUI tests
remain unrun.

With the target libraries and loader in SYSROOT, run `make gui-test`
for one selection under QEMU user mode. The shared Python harness uses
a disposable HOME, Xvfb, xauth, xdotool, xprop and host Xlib. It also
checks initialization without DISPLAY. Use `make link` to require a
complete executable without opening a display.
