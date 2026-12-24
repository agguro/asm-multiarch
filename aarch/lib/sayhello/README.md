# UTF-16LE greeting

From nasm-archive/examples/qt/qtwidgetnasm/asm/sayhello.asm and
[the x86_64 module](../../../x86_64/lib/sayhello/README.md).
The Armv8-A AAPCS64 function sayhello takes no arguments and changes
only x0, returning a two-byte-aligned pointer to “Hello from Nasm.”
Borrow the string while the module is loaded. Never free or modify it.
The 35 bytes include the terminating zero code unit and one padding byte.

Use cross binutils with `make` for sayhello.a and sayhello.so under
build/release/default. Run `make test-all` to check static and shared
callers with the target loader and QEMU. Release and DWARF tests verified
pointer stability, alignment, all bytes and read-only ELF load permissions.

The optional `make widget` uses the existing C++11 consumer in
x86_64/examples/tui/basics/QT/qtwidgetnasm. Its four input files match
the archive. The original qmake generator remains retired. The target Qt5
Widgets package, cross C++ driver and host moc and uic were unavailable.
With those installed, run the resulting widget/qtwidgetnasm inside a
disposable Xvfb session under QEMU with the matching Qt sysroot. Expect
the greeting near the top left of an 800 by 600 window. Resize and close
it to verify normal exit. Widget build and interaction remain untested.
