# UTF-16 code units

From nasm-archive/examples/qt/qtwidgetnasm/asm/qchar.asm and
[the x86_64 module](../../../x86_64/lib/qchar/README.md). Both LP64D
leaf routines use only integer registers on little-endian RV64GC Linux.

* getunicode reads two bytes at a0 and returns the unsigned value in a0.
  Byte loads use t0 and accept odd addresses. A surrogate remains a single unit.
* setunicode returns G (U+0047) in the low 16 bits of a0. This assembly
  convention preserves the upper 48 bits. A C ABI wrapper must zero-extend
  the result before returning a uint16_t. The shifts and OR change
  no memory. This routine changes only a0.

Use cross binutils and `make` for qchar.a and qchar.so under
build/release/default. Qt is unnecessary. Run `make test-all` to test
both linkages under QEMU user mode with the target loader. Release and
DWARF probes checked all 65536 unaligned units, surrounding guard bytes,
unchanged input and a seeded upper register value. Success exits zero.
