# A UTF-16 greeting for a Qt caller

The Linux AMD64 SysV leaf function `sayhello` takes no arguments.
RAX returns a two-byte-aligned pointer to the read-only UTF-16LE
string `Hello from Nasm.`. Only RAX changes. Keep the module loaded
while using the borrowed pointer. Never free or modify it.

The period's high zero byte, a complete zero code unit and one extra
padding byte account for the original four trailing zeros. Only the
zero code unit terminates the string. RIP-relative addressing lets the
same object serve both static and shared links.

## Build and verification

GNU make and binutils produce sayhello.a and sayhello.so without Qt.
Run `make` for release or `make debug` for DWARF. `make -j4 test-all`
passed both modes. The [Python test](../../tests/gui/sayhello.py) checks
the entire 35-byte payload, alignment, pointer stability and read-only
mapping. The assembly module has no runtime dependencies.

## Optional widget consumer

The original Qt C++11 application constructs an 800 × 600 MainWindow
and uses the returned pointer to populate a 27-point QLabel. The
optional `make widget` target uses Qt 5 moc, uic, pkg-config and a
C++11 compiler to link the archive into the original non-PIE host.
Use `MODE=debug` for DWARF. Qt Widgets was unavailable locally.
In an isolated virtual desktop launch
`build/release/widget/qtwidgetnasm`, verify the exact greeting near
(20, 30), resize the window and close it. Check for exit status zero.

The archive project at `nasm-archive/examples/qt/qtwidgetnasm` matches
`x86_64/examples/tui/basics/QT/qtwidgetnasm` for the host sources.
GNU-as references are `nasm-review/examples/qt/qtwidgetnasm/asm/sayhello.s`
and `x86_64_consolidated/gui/sayhello/sayhello.s`.
