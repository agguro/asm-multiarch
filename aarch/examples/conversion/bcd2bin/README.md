# Reverse double dabble

The [NASM demonstration](../../../../x86_64/examples/tui/basics/bcd2bin/)
and staging conversion use [leading-zero bisection](../../../lib/math/README.md)
to skip unused bits and digits. This port retains the
[corrected rotation](../../../../x86_64/examples/conversion/bcd2bin/)
on every pass. After a right shift, digits 8 through 12 are corrected
by subtracting three. EXTR transfers the last two bits together.

[Bcd2bin](convert.s) accepts sixteen valid packed decimal digits in x0
and returns their unsigned binary value in x0. AAPCS64 volatile registers
and flags may change. Invalid digits are unchecked. The test caller uses
the convert_word alias.

Use [the Armv8-A tools](../../../README.md) with `make`, `make debug`,
`make test-all` or `make clean`. Run
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/debug/default/bcd2bin`
to print the debugger hint. Break at inspect_result to see
9999999999999999 in x0. Both QEMU modes passed 11,632 conversions,
the traced register result, exact hint and failed output checks.
Listings accompany the objects. DWARF replaces STABS. The separate
`make profile` requires native AArch64 Callgrind and was unrun.
