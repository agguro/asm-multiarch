# Binary to packed decimal in the debugger

On Linux AMD64, build the stripped PIE and its DWARF counterpart with
GNU make and binutils. The program prints a debugger hint. Inspect the
conversion just before the write.

```sh
make
./build/release/bin2bcd
make debug
gdb -nx -batch -ex 'break *inspect_result' -ex run -ex 'print /x $rax' -ex continue build/debug/bin2bcd
make -j4 test-all
make profile
```

The sample 0x002386f26fc0ffff gave 0x9999999999999999 in RAX under GDB.
The debugger run exited normally. Both builds create assembler listings.
DWARF replaces STABS. The separate profile target ran Valgrind Callgrind
with instruction and jump collection, writing under build/debug.

## Double dabble

[Bin2bcd](convert.s) accepts an unsigned quadword in RDI and returns
the lowest sixteen decimal digits packed into RAX using SysV volatile
registers. Values over 9999999999999999 lose high digits. For wider
results see the [conversion library](../../../lib/conversion/README.md).

Single digits return immediately. [nlz_bisect](../../../lib/math/nlz_bisect.s)
counts leading zeros by the Hacker's Delight method. Align the first
one, shift the first three bits without intermediate corrections, then
add three to each digit of five or more before shifting in the next bit.
Doubling the added three bridges the gap between decimal and hexadecimal
carry. For inputs fitting sixteen digits, skip one leading nibble per
four pending bits. Wider inputs check every nibble to keep low digits
correct through overflow.

The source and lowercase makefile are in
`x86_64/examples/tui/basics/bin2bcd`. Both that NASM source and
`x86_64_consolidated/conversion/bin2bcd/bin2bcd.s` used RCX after NLZ
had counted it down to zero. This version uses the returned RAX count.
The older width-specific archive examples have separate library mappings.

Native Python 3 tests passed 11,636 conversions per build through a test
shared object. These include all values below 10000, reproducible samples
and boundaries at every decimal width, and four overflowing inputs.
The tests also check exact stdout and a failed write through
[write_span](../../../lib/io/write_span.s).
