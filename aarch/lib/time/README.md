# Gregorian calendar helpers

These Armv8-A AAPCS64 routines follow the six NASM sources in
`nasm-archive/libraries/source/datetime` and the
[x86_64 time library](../../../x86_64/lib/time/README.md). Historical
system and time groups share one calendar library. Pass a valid unsigned
value in x0 and read the full result in x0. No validation or clock access.

| Entry points | Input | Result |
|---|---|---|
| [daysinmonth, daysinmonth_legacy](daysinmonth.s) | month 1–12 | common-year length |
| [trimester](trimester.s) | month 1–12 | quarter 1–4 |
| [quadrimester](quadrimester.s) | month 1–12 | four-month group 1–3 |
| [semester](semester.s) | month 1–12 | half year 1–2 |
| [shiftedmonth, easter_shifted_month](shiftedmonth.s) | month 1–12 | March 1 through February 12 |
| [is_weekend](weekend.s) | ISO weekday 1–7 | Saturday or Sunday gives 1 |
| [leapyear, is_leapyear, is_leapyear_bin](leapyear.s) | unsigned 64-bit year | leap gives 1 |
| [is_leapyear_packedbcd, is_leapyear_packedbcd_horner](leapyear.s) | four packed decimal digits | leap gives 1 |

Both table-free month formulas exploit the parity reversal in August.
The archive credits Hacker’s Delight as inspiration. The legacy version
starts with 28 or 29 and uses a borrow to exclude February from the
two-day adjustment. The other version starts with 30 or 31 and toggles
bit one for February. Add the leap predicate only for February.

Year zero follows proleptic Gregorian rules. The archive leapyear entry
saves its temporary registers. The other binary names share a leaf.
The direct BCD predicate uses decimal tens parity and switches to the
century for xx00. The Horner variant decodes all digits first.

Run `make test-all` for release and DWARF calendar.a and calendar.so,
ELF inspection and a QEMU archive-linked probe. Both builds passed
50,103 comparisons with Python calendar and integer formulas covering
every month and weekday, years 0000–9999 and four large binary inputs.
