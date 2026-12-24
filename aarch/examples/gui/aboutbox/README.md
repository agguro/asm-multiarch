# aboutbox on AArch64

Compare a fresh About dialog per click with a reusable hidden dialog.

The subtree selection forwards argc and argv and centers a click prompt.
The archive selection from nasm-archive/projects/agguro/AboutBox uses NULL
arguments and a blank parent. Both use a 220 by 150 window. Select with
VARIANT=subtree or VARIANT=archive for PIE. VARIANT=historical requests
the archive non-PIE link. GdkPixbuf closes the loader before consuming
its image. The test compares embedded pictures and logo bytes. Missing
original archive artwork uses the review picture and shared logo as in
the maintained reference. GUI checks open and dismiss the dialog twice,
compare window identities and avoid following its website link.

See [the maintained x86_64 version](../../../../x86_64/examples/gui/aboutbox/README.md)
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
