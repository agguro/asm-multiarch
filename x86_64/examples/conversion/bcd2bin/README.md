# Packed decimal to binary in the debugger

The program converts 16 packed nines. It prints only the original
debugger hint. Use Linux AMD64, GNU make, binutils and GDB.

```sh
make
./build/release/bcd2bin
make debug
gdb -nx -batch -ex 'break *inspect_result' -ex run -ex 'print /u $rax' -ex continue build/debug/bcd2bin
make -j4 test-all
make profile
```

The breakpoint showed 9999999999999999 and the process exited normally.
The Makefile creates assembler listings beside the objects. Release
is stripped. Debug uses DWARF in place of STABS. The separate profile
target ran Valgrind Callgrind with instruction and jump collection and
saved its output under build/debug.

## Algorithm and history

The source and lowercase makefile are in
`x86_64/examples/tui/basics/bcd2bin`. The staging version is
`x86_64_consolidated/conversion/bcd2bin/bcd2bin.s`. Both accept packed
digits despite the reversed direction in one internal comment.
The archive's separate width-specific examples and their review ports
are covered by the [conversion library](../../../lib/conversion/README.md).

[Bcd2bin](convert.s) accepts valid packed digits in RDI and returns
unsigned binary in RAX, using SysV volatile registers. A single digit
returns immediately. [nlz_bisect](../../../lib/math/nlz_bisect.s)
counts leading zero bits using the Hacker's Delight method. This limits
the bit loop and skips complete zero nibbles on each correction pass.
The historical restore loop consumed that skip count on the first pass.
Here a scratch copy preserves it. Each shift transfers one bit through
carry. Subtracting three from shifted digits above four reverses the
decimal correction. The last two bits need no adjustment.

Native Python 3 tests passed 11,632 calls per build through a temporary
test library, including 0 through 9999, every digit width up to 16,
and reproducible random values. They also check the exact hint and
a failed write. The executable uses [write_span](../../../lib/io/write_span.s).
