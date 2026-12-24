# gtkstatusbar on AArch64

Show the last clicked button label in the status bar.

The original GTK 3 subtree example sets LANG=C and uses a GdkPixbuf
logo. OK and APPLY share a context. The callback formats a local
256-byte message. A QEMU probe uses target snprintf with synthetic GTK
arguments and checks both messages and a truncation at exactly 256
characters. The full GUI still needs GTK.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/gtkstatusbar/README.md)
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
