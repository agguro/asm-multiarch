# UTF-16 code units

From nasm-archive/examples/qt/qtwidgetnasm/asm/qchar.asm and
[the x86_64 module](../../../x86_64/lib/qchar/README.md). Both AAPCS64
leaf routines use only integer registers on little-endian Armv8-A Linux.

* getunicode reads two bytes at x0 and returns the unsigned value in x0.
  Unaligned normal memory is supported. A surrogate remains a single unit.
* setunicode returns G (U+0047) in the low 16 bits of x0. Declare a
  16-bit return type. MOVK leaves the upper 48 bits intact and changes
  no memory. Both routines preserve NZCV and all other registers.

Use cross binutils and `make` for qchar.a and qchar.so under
build/release/default. Qt is unnecessary. Run `make test-all` to test
both linkages under QEMU user mode with the target loader. Release and
DWARF probes checked all 65536 unaligned units, surrounding guard bytes,
unchanged input and a seeded upper register value. Success exits zero.
