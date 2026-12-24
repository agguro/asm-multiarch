# Unsigned 128-bit binary output

The sample prints two copies of 0x0123456789ABCDEF as one 128-bit
line of zeros and ones. Each round clears carry, rotates the low half
into the high half, and collects the outgoing bit in AL. All leading
zeros remain visible, as in the original demonstration.

## Build and inspect

Use GNU make and binutils on Linux AMD64.

```sh
make
./build/release/bits128tobinary
make -j4 test-all
make profile
```

The stripped and DWARF builds both generate assembler listings.
The optional profile target ran Valgrind Callgrind with instruction
and jump collection on the debug binary. Output stays under build/debug.

## Calling convention and provenance

[Bits128ToBinary](main.s) takes the high and low halves in RDX and
RAX, with RDI pointing to 128 writable bytes. The buffer receives
exactly 128 ASCII digits without a terminator. The routine preserves
general registers and arithmetic flags. The [shared entry code](../../../include/macros/show_u128.inc)
prints the heading and result with [write_span](../../../lib/io/write_span.s).
A failed write exits 1.

The source and lowercase makefile are in
`x86_64/examples/tui/basics/bits128tobinary`. The staging translation is
`x86_64_consolidated/conversion/bits128tobinary/bits128tobinary.s`.
These subtree examples have no matching archive or review mapping.
The maintained build replaces STABS with DWARF.

Native Python 3 tests passed in both modes. The [assembly probe](../../../tests/conversion/probe_u128.s)
checks register and flag preservation. The test compares all digits
and adjacent guard bytes for 387 inputs, including zero, both 64- and
128-bit maxima, every single-bit position and 256 reproducible samples.
It also checks the complete sample display and a failed write.
