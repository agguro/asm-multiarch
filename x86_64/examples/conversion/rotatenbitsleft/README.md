# Rotate a significant bit string left once

The input 10 is 1010 in binary. Move its leading one to the end and
0101 gives 5. This is the one-based survivor when every second person
is removed from a circle. Starting with positions 1 through 10, the
first pass leaves 1, 3, 5, 7 and 9. The next leaves 1, 5 and 9.
Continuing around the circle leaves 5. The original cites
[Numberphile](https://www.youtube.com/watch?v=uCsD3ZGzMgE).

## Build and inspect

Use Linux AMD64 with GNU make, binutils and GDB. The program writes
only the debugger hint. The breakpoint showed RAX = 5 and the process
exited normally.

```sh
make
./build/release/rotatenbitsleft
make debug
gdb -nx -batch -ex 'break *inspect_result' -ex run -ex 'print /u $rax' -ex continue build/debug/rotatenbitsleft
make -j4 test-all
make profile
```

The two builds generate listings, with stripped release and DWARF debug
output. The optional profile target ran Valgrind Callgrind with instruction
and jump collection. Native Python 3 tests passed in both builds for
424 distinct unsigned inputs, including zero and all bit widths. The
first 256 positive values also matched a circle simulation. Tests check
the exact hint and a failed write.

## Implementation and history

The NASM source and lowercase makefile are in
`x86_64/examples/tui/basics/rotatenbitsleft`. The staging translation is
`x86_64_consolidated/conversion/rotatenbitsleft/rotatenbitsleft.s`.
Both match the carry sequence in the [Josephus example](../../algorithms/josephus/README.md).
The original walkthrough mixes 42 with the bits of 21. For 42 the
six-bit value 101010 rotates to 010101, giving 21.

[Rotatenbitsleft](main.s) retains the debugger name and tail-calls
[rotateLeft](../../../lib/math/josephus.s) with unsigned RDI and
result in RAX. SysV volatile registers and flags may change. The
[leading-zero bisection](../../../lib/math/nlz_bisect.s) follows
Hacker's Delight. Rotate the first one to bit 63, move it into carry,
save flags across the reverse rotation, then rotate the saved carry
into bit zero. The library handles zero explicitly and clears carry
even if the first rotation count is zero.
