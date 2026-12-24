# Three x87 sine cycles

Use a synthetic date to explore calendar arithmetic and x87 rounding.
The historical labels describe illustrative sine waves and have no
diagnostic value.

```sh
make
./build/release/biorhythm 20000229
make -j4 test-all
```

GNU make and binutils produce a Linux AMD64 PIE without a C runtime.
Use `make debug` for `build/debug/biorhythm`. Supply exactly eight
ASCII digits in YYYYMMDD order, from 00010101 through the current
UTC day. The program writes three signed percentages for periods of
23, 28 and 33 days. Today's date produces three zeros. Wrong argument
counts print usage on stdout. Invalid dates produce a diagnostic on
stderr. Usage, date, clock and write failures exit 1.

## Calculation

[Calendar helpers](../../../lib/time/README.md) check month lengths
and Gregorian leap years. Moving January and February to the end of
the previous year makes March month zero. Count 365 days per completed
year, add fourth years, subtract centuries and restore multiples of
400. The month offset is floor((153 × month + 2) / 5). This gives
719468 for 1970-01-01 on a scale starting at 0000-03-01.

Convert gettimeofday seconds to UTC days and subtract the input date
on that same scale. For each period, FSIN evaluates the angle in radians
and FISTP rounds 100 times the sine to nearest with ties to even.
The archive's backwards decimal loop supplies the signed digits.
[write_span](../../../lib/io/write_span.s) writes exact byte counts.

## Provenance and verification

Despite its extension, `nasm-archive/projects/biorhythm/biorhythm.asm`
uses GNU as in Intel syntax. Its Makefile selects a stripped executable.
`nasm-review/projects/biorhythm/biorhythm.s` retains that calculation.
`x86_64_consolidated/tui/biorhythm/biorhythm.s` converts it to AT&T.
All three overwrite the running day count during century division.
This version preserves the accumulator, checks each digit and actual
month length, and excludes string terminators from output.

Native release and DWARF tests passed 69 cases per build. Python 3
checks 52 synthetic dates against UTC calendar differences and sine
values reduced modulo each period, plus 14 invalid inputs, two usage
cases and a failed write. The date checks allow a UTC midnight rollover.
