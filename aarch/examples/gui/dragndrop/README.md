# dragndrop on AArch64

Move an undecorated 230 by 150 window on a single left press.

The original GTK 3 example reads root coordinates as LP64 doubles and
truncates toward zero for gtk_window_begin_move_drag. Preserve the event
time. All presses return true. The isolated QEMU callback probe passed
right, double and single left presses, including fractional and negative
coordinates and a timestamp with bit 31 set. Actual window movement
requires GTK and a private display.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/dragndrop/README.md)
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
