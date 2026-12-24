# Report X11 screen information

This console program connects to DISPLAY, prints the display name,
width, height, connection descriptor and root depth, then closes the
connection. It creates no window. The [Xlib field definitions](../../../include/macros/xlib.inc)
are shared with x11hello and assume Linux AMD64 layout.

The original passed a Display pointer to XDisplayName, which takes a
string pointer. Passing NULL now selects the environment name. A failed
connection exits one before reading any fields. Normal completion
explicitly exits zero through libc so buffered output reaches a pipe.

## Build and verification

GNU make and binutils link a Linux AMD64 PIE with Xlib and libc.
Run `make` for stripped release or `make BUILD_MODE=debug` for DWARF.
Both generate listings. The old STABS debugging recipe is represented
by DWARF and a separate `make callgrind` target with instruction and
jump collection. Profiles stay in a private temporary directory.

`make test-all callgrind` passed. The [Python test](../../../tests/gui/x11info.py)
uses Xvfb and xauth to verify the report for screen 0 (640 × 480 at
depth 24) and screen 1 (800 × 600 at depth 16). It checks the numeric
descriptor, exact remaining output, status and failure without DISPLAY.
GDB injects depth 1 into the debug formatter to check the original
monochrome message and extra newline. No monochrome server was tested.

## Provenance

The example credits Brian Hammond's connect.c, 2/9/96. NASM sources in
`nasm-archive/examples/X11` and `x86_64/examples/gui/X11/x11info`
match byte for byte. The version in `x86_64/examples/tui/basics/x11info`
describes reconstruction from the compiled C program and moves the
same working variables to BSS. All three calculate the same fields.
The maintained version keeps the pointers in saved registers. GNU-as
references are `nasm-review/examples/X11/x11info.s` and
`x86_64_consolidated/gui/x11info/x11info.s`.
