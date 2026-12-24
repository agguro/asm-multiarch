# gtkalignment on RISC-V 64

Anchor two buttons at the bottom right with nested GtkAlignment widgets.

The GTK 3 subtree example passes four single-precision arguments in
fa0 through fa3. The outer alignment fills the width and the inner alignment
keeps the OK and Close row at natural size. Resize to check placement.
The buttons demonstrate layout and have no click actions.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/gtkalignment/README.md)
for historical references and asset provenance.
Use `make variants` for default in release and debug with
GNU cross binutils. Objects target RV64GC Linux LP64D. The shared
rules check ELF sections, relocations and disassembly. On this host
target GTK 3 and GObject are missing. Linking failed and GUI tests
remain unrun.

With the target libraries and loader in SYSROOT, run `make gui-test`
for one selection under QEMU user mode. The shared Python harness uses
a disposable HOME, Xvfb, xauth, xdotool, xprop and host Xlib. It also
checks initialization without DISPLAY. Use `make link` to require a
complete executable without opening a display.
