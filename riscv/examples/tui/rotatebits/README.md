# Two rotation demonstrations

Use `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/subtree/rotatebits`.
The [subtree version](../../../../x86_64/examples/tui/rotatebits/README.md)
displays six bits of 0xff64. Both srol by three and sror by two
start from the same value. The sign stays fixed and the rotated
five-bit bodies match because the distances sum to five.

`make VARIANT=archive` selects nasm-archive/examples/basics/rotatebits.asm.
The significant leading one of 10856 moves to bit zero through the
[Josephus helper](../../../lib/math/README.md), whose leading-zero
bisection follows Hacker’s Delight. Explicit shifts and addition format all 64 bits.

Both programs return 1 for a reported output failure. `make variants`
checks release and DWARF under QEMU against independent string slices
and tests output to /dev/full.
