# Unsigned 128-bit hexadecimal display

The [NASM example](../../../../x86_64/examples/tui/basics/bits128tohexadecimal/)
and staging conversion show two copies of 0x0123456789ABCDEF. This port
keeps the [maintained display](../../../../x86_64/examples/conversion/bits128tohexadecimal/README.md)
and [write_span](../../../lib/io/README.md) error handling.

Each inner loop shifts four bits through carry into a digit accumulator.
Adding seven after ASCII 9 produces uppercase A through F.

[Bits128ToHexadecimal](main.s) takes the destination in a0, low half in a1
and high half in a2. It writes exactly 32 ASCII digits, including any
leading zeros, without a terminator. All general registers
are preserved. The sample trims leading zeros.

Use [the RV64GC tools](../../../README.md) from this directory.

```sh
make
qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/bits128tohexadecimal
make -j4 test-all
make clean
```

Both QEMU modes passed 387 guarded conversions, register checks,
exact output and failed writes. Listings accompany objects and debug uses
DWARF. The optional profile target needs native RISC-V 64 Callgrind and was
unrun.
