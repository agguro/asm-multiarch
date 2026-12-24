# Unsigned 128-bit binary display

The [NASM example](../../../../x86_64/examples/tui/basics/bits128tobinary/)
and staging conversion show two copies of 0x0123456789ABCDEF. This port
keeps the [maintained display](../../../../x86_64/examples/conversion/bits128tobinary/README.md)
and [write_span](../../../lib/io/README.md) error handling.

Each round doubles both halves through carry. ADC captures the outgoing
high bit before the count changes the flags.

[Bits128ToBinary](main.s) takes the destination in x0, low half in x1
and high half in x2. It writes exactly 128 ASCII digits, including any
leading zeros, without a terminator. All general registers and NZCV
are preserved. The sample keeps the full width.

Use [the Armv8-A tools](../../../README.md) from this directory.

```sh
make
qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/bits128tobinary
make -j4 test-all
make clean
```

Both QEMU modes passed 387 guarded conversions, register and flag checks,
exact output and failed writes. Listings accompany objects and debug uses
DWARF. The optional profile target needs native AArch64 Callgrind and was
unrun.
