# Double dabble

The [NASM demonstration](../../../../x86_64/examples/tui/basics/bin2bcd/)
and staging copy used an exhausted counter after counting leading zeros.
This port follows the [corrected version](../../../../x86_64/examples/conversion/bin2bcd/)
using the result of [nlz_bisect](../../../lib/math/README.md).
Single digits return immediately. Start with three bits and add three
to digits of five or more before shifting in each new bit. When the
result fits, skip one leading nibble per four pending bits.

[Bin2bcd](convert.s) takes an unsigned 64-bit x0 and returns the lowest
sixteen decimal digits packed in x0. Overflows discard the high digits
without reporting an error. AAPCS64 volatile registers and flags may
change. The test caller uses the convert_word alias.

Use [the Armv8-A tools](../../../README.md) with `make`, `make debug`,
`make test-all` or `make clean`. Run
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/debug/default/bin2bcd`
to see the debugger hint. Break at inspect_result for 0x9999999999999999
in x0. Both QEMU modes passed 11,636 conversions, including four
overflows, register tracing, exact hint and failed writes. Listings
accompany the objects. DWARF replaces STABS. The separate `make profile`
requires native AArch64 Callgrind and was unrun.
