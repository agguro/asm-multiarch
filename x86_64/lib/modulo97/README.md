# Decimal checks with carry

`make` builds libmodulo97.a as in the original project and a PIC
libmodulo97.so as in staging. Listings accompany both modes.
`make -j2 test-all` checks both spellings of every export, boundary
values, every suffix for payloads 0 through 96, invalid characters at
each position, carry and preserved inputs through an assembly probe.
All data is synthetic.

| Original suffix after modulo97. | Arguments | Result | Clobbers besides flags |
|---|---|---|---|
| checkLength | RDI expected length, RSI terminated string | RAX actual length, carry on mismatch | RAX RCX |
| parseNumber | RDI length, RSI byte span | RAX unsigned decimal or carry with one-based bad position | RAX RCX RDX |
| calculate | RDI unsigned value | RAX remainder 0 through 96 | RAX RDX R8 |
| check | RDI payload times 100 plus suffix | carry on mismatch with raw remainder | RAX RCX RDX RDI R8 |

The archive and tui/modulo97 NASM modules agree byte for byte. The basics
subtree capitalizes both components, e.g. Modulo97.CheckLength. Aliases
retain those entry points. The review and staging conversions preserve
the SCASB scan and the LODSB, shift-add and LOOP parser. Both are retained.
The old 20-digit rejection used uninitialized RCX and allowed longer
inputs through. Counts outside 1 through 19 now fail at position 1 before
reading. All 19-digit inputs fit an unsigned register. Division uses a
volatile divisor to preserve RBX, and the internal call is aligned.
The check uses raw 00 for zero remainder. This is historical arithmetic
for teaching, with no claim of current document or account validity.
