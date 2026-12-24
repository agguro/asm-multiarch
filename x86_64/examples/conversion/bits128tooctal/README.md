# Unsigned 128-bit octal output

The sample shows 0x0123456789ABCDEF0123456789ABCDEF in octal.
The first digit takes two bits, leaving exactly 42 three-bit groups.
Rotate the low half into the high half through carry and collect
each outgoing bit in AL. Only the caller strips leading zeros for
display, retaining a single digit for zero.

## Build and inspect

Use GNU make and binutils on Linux AMD64.

```sh
make
./build/release/bits128tooctal
make -j4 test-all
make profile
```

The stripped and DWARF builds both generate assembler listings.
The optional profile target ran Valgrind Callgrind with instruction
and jump collection on the debug binary. Output stays under build/debug.

## Calling convention and provenance

[Bits128ToOctal](main.s) takes the high and low halves in RDX and
RAX, with RDI pointing to 43 writable bytes. The buffer receives
exactly 43 ASCII digits without a terminator. The routine preserves
general registers and arithmetic flags. The [shared entry code](../../../include/macros/show_u128.inc)
prints the heading and result with [write_span](../../../lib/io/write_span.s).
A failed write exits 1.

The source and lowercase makefile are in
`x86_64/examples/tui/basics/bits128tooctal`. The staging translation is
`x86_64_consolidated/conversion/bits128tooctal/bits128tooctal.s`.
These subtree examples have no matching archive or review mapping.
The maintained build replaces STABS with DWARF.

Native Python 3 tests passed in both modes. The [assembly probe](../../../tests/conversion/probe_u128.s)
checks register and flag preservation. The test compares all digits
and adjacent guard bytes for 387 inputs, including zero, both 64- and
128-bit maxima, every single-bit position and 256 reproducible samples.
It also checks the complete sample display and a failed write.
