# Josephus: every second position

With ten positions in a circle, remove 2, 4, 6, 8, 10 and continue around
the circle until position 5 remains. The original demonstration leaves the
result in a register, not in the message printed to stdout.

    make debug
    gdb build/debug/josephus
    break survivor_ready
    run
    print /d $rax
    continue

The debugger should show 5. The program writes exactly
"This program must be viewed in a debugger." and a newline.

The archive's Josephus-Problem and josephus-problem sources differ only in
name. Review copies and staging retain the same carry rotation. The original
normal and DWARF recipes correspond to make release and make debug; both
are Linux AMD64 PIEs. Use make check, make test, make test-all, make smoke,
make size, make disasm or make clean (also pristine). No external libraries.

[rotateLeft](../../../lib/math/josephus.s) calls the original bisection
method [nlz_bisect](../../../lib/math/nlz_bisect.s), not the POPCNT variant.
The process uses [write_span](../../../lib/io/write_span.s). At entry to
both math routines RDI is an unsigned count, result in RAX, scratch as in
the headers. Bisection now treats the high bit as unsigned; the aligned
nested call and explicit carry initialization also handle full-width input.
Zero yields zero survivors and 64 leading zeros.

Both builds passed stdout and 677 input pairs against circular elimination
and power-of-two boundaries through UINT64_MAX. Native GDB verified RAX=5.
Archive references: Hacker's Delight (second edition) and
[Numberphile](https://www.youtube.com/watch?v=uCsD3ZGzMgE).
