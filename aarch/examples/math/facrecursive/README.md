# Recursive factorial

Agguro, 2013. See [the x86_64 history](../../../../x86_64/examples/math/facrecursive/README.md).
Run `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/facrecursive/facrecursive 20`.
The first line gives 20!=2432902008176640000. PROGRAM=facrec selects
the sibling’s shorter name and usage. One or two ASCII digits select
0 through 20. Invalid arguments print help and return zero.

Each recursive call saves n and x30 in a 16-byte stack frame. The base
case returns one. On return UMULH and MUL form the high and low halves
of the product. The high half is always zero in range. Only calculation
and call overhead are timed. Tests compare all inputs with Python,
including leading zeros, invalid arguments and failed output.
`make probe` exercises the decimal helper on full-width values.

Use `make variants` to check both names in release and DWARF under QEMU
user. GNU as and ld produce Armv8-A PIEs and listings in build/<mode>/<name>.
The [variable-width formatter](../../../lib/math/README.md) divides four
32-bit limbs and skips zero high limbs. Elapsed CLOCK_REALTIME has nine
fractional digits. Backwards time and returned clock or write errors exit 1.
Native Callgrind remains unrun.
