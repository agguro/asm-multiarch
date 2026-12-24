# Three illustrative sine cycles

Use a synthetic date with `make` and
`qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/biorhythm.stripped 20000229`.
The historical labels have no diagnostic value. Input must contain
eight ASCII digits YYYYMMDD from 00010101 through today in UTC.
Usage goes to stdout and invalid dates to stderr. Errors exit 1.
The program exits 77 without the D bit of AT_HWCAP. No libc or math library is used.

The Intel-syntax GNU as source nasm-archive/projects/biorhythm/biorhythm.asm
and the [x86_64 port](../../../../x86_64/examples/tui/biorhythm/README.md)
supply the calendar and rounding lesson. [Calendar helpers](../../../lib/time/README.md)
validate each date. March starts the year so February ends it. The
month offset is floor((153 × month + 2) / 5) with March numbered zero.
Keep the accumulated days separate from the century quotient. Subtract
the input index from the UTC day index using 719468 for 1970-01-01.

For periods 23, 28 and 33, first reduce elapsed days modulo the period.
Center the phase within half a turn and evaluate the sine series through
degree 25 in binary64. FCVT.W.D with RNE rounds 100 times the result to nearest
with ties to even. This replaces x87 FSIN and FISTP for the finite set
of phases. A backward decimal loop writes signed percentages.

`make test-all` checks the stripped release and DWARF versions under
QEMU. Each passed 52 synthetic dates covering all phase residues,
14 invalid dates, two usage errors and one failed write against Python
UTC calendar arithmetic and math.sin. Tests allow midnight rollover.
