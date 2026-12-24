# simplewindow on AArch64

Show a titled top-level window with GTK defaults.

This minimal GTK 3 subtree example forwards argc and argv. Expect
A simple window as the title. No size or position is requested. Closing
the window should terminate the main loop and return status zero.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/simplewindow/README.md)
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
