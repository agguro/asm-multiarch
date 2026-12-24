# Rotate a significant bit string

The [NASM example](../../../../x86_64/examples/tui/basics/rotatenbitsleft/)
and staging conversion use the same carry sequence as Josephus.
[Rotatenbitsleft](rotate.s) preserves the debugger name and tail-calls
[rotateLeft](../../../lib/math/README.md) following the
[maintained revision](../../../../x86_64/examples/conversion/rotatenbitsleft/).
Pass an unsigned value in x0. Ignore leading zeros and move the leading
one to the low end. Zero returns zero. AAPCS64 volatile registers and
NZCV may change. The probe uses the convert_word alias.

Ten is 1010, which rotates to 0101 or five. Likewise 42 is 101010 and
rotates to 21. The result gives the surviving position when removing
every second member of a circle. See the original
[Numberphile reference](https://www.youtube.com/watch?v=uCsD3ZGzMgE).

Use [the Armv8-A tools](../../../README.md) with `make` or `make debug`.
Run `qemu-aarch64 -L /usr/aarch64-linux-gnu build/debug/default/rotatenbitsleft`.
The program prints the debugger hint. Break at inspect_result for x0=5.
`make test-all` passed that trace, failed output and 424 rotations per
mode including 256 circle simulations. Use `make clean` for local products.
Native Callgrind was unavailable for the optional profile target.
