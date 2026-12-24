# Unsigned 128-bit decimal display

The [NASM example](../../../../x86_64/examples/tui/basics/bits128todecimal/)
and staging conversion show two copies of 0x0123456789ABCDEF. This port
keeps the [maintained display](../../../../x86_64/examples/conversion/bits128todecimal/README.md)
and [write_span](../../../lib/io/README.md) error handling.

Carry shifts split the input into four 32-bit limbs. Divide from the
highest limb down, feeding each remainder into the next partial dividend.
Store the final remainder backwards and repeat for all 39 places.

[Bits128ToDecimal](main.s) takes the destination in x0, low half in x1
and high half in x2. It writes exactly 39 ASCII digits, including any
leading zeros, without a terminator. All general registers and NZCV
are preserved. The sample trims leading zeros.

Use [the Armv8-A tools](../../../README.md) from this directory.

```sh
make
qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/bits128todecimal
make -j4 test-all
make clean
```

Both QEMU modes passed 387 guarded conversions, register and flag checks,
exact output and failed writes. Listings accompany objects and debug uses
DWARF. The optional profile target needs native AArch64 Callgrind and was
unrun.
