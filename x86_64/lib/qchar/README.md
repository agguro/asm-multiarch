# UTF-16 code unit helpers

Both routines are dependency-free Linux AMD64 SysV leaf functions.
They require the baseline integer instruction set.

| Symbol | Input | Result | Clobbers |
| --- | --- | --- | --- |
| getunicode | RDI points to two readable bytes | RAX holds the unsigned little-endian 16-bit value | RAX, arithmetic flags |
| setunicode | None | AX holds U+0047 (G) | AX only |

A code unit can be half of a surrogate pair. getunicode reads exactly
one unit, with no decoding or validation. Despite its name, setunicode
returns a constant without modifying memory. Use a 16-bit return type
in a C-compatible declaration.

## Build and verification

GNU make and binutils produce qchar.a and qchar.so. Use `make` for
release and `make debug` for DWARF. No Qt installation is needed.
`make -j4 test-all` passed both modes. The [Python test](../../tests/gui/qchar.py)
checked every 16-bit value at an unaligned address with guard bytes.
The [assembly probe](../../tests/gui/qchar_probe.s) linked the archive and
verified that setunicode preserves the high 48 bits of RAX.

The original is `nasm-archive/examples/qt/qtwidgetnasm/asm/qchar.asm`.
The subtree copy in `x86_64/examples/tui/basics/QT/qtwidgetnasm/asm`
is identical. The widget uses only sayhello. The GNU-as versions
in `nasm-review/examples/qt/qtwidgetnasm/asm` and
`x86_64_consolidated/gui/qchar` preserve both register contracts.
