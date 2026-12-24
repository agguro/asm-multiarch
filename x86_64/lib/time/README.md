# Gregorian calendar helpers

Linux AMD64 leaf routines with no dependencies. Pass one value in RDI;
read RAX. Inputs must be valid; there is no range validation. No need to
set the system clock. See source contracts for register clobbers.

| Symbol | Input | Result |
|---|---|---|
| [daysinmonth, daysinmonth_legacy](daysinmonth.s) | January 1 .. December 12 | 28, 30 or 31, common year |
| [trimester](trimester.s) | month 1..12 | quarter 1..4 |
| [quadrimester](quadrimester.s) | month 1..12 | four-month group 1..3 |
| [semester](semester.s) | month 1..12 | half year 1..2 |
| [shiftedmonth, easter_shifted_month](shiftedmonth.s) | month 1..12 | March 1 .. February 12 |
| [is_weekend](weekend.s) | ISO weekday 1..7 | Saturday or Sunday = 1 |
| [leapyear, is_leapyear, is_leapyear_bin](leapyear.s) | unsigned binary year | leap = 1 |
| [is_leapyear_packedbcd, is_leapyear_packedbcd_horner](leapyear.s) | four packed BCD digits in DI | leap = 1 |

For February add the leap predicate to the common-year length. Years
use the proleptic Gregorian rule, including year zero. The packed test
uses tens parity as well as units: for example 0x2012 is divisible by four
in decimal despite the low two binary bits of the packed value.

## Coverage and testing

Compared the six NASM datetime sources (elf64, no alternate build flags),
their review and staged system ports and the separate subtree and staged
time routines. The two day-count tricks and register-preserving archive
leap predicate remain available. The BCD branchless version now preserves
RBX and tests decimal divisibility; staging's Horner version remains a
second entry. Trimester restores the archive's month bias because the
subtree accidentally used the four-month formula. Equivalent shifts share
one implementation. The ISO weekend predicate comes from the subtree.

Run make, make check (style and ELF), make smoke or make test. The tests
use Python calendar as an independent oracle. Both native shared builds
passed 50,103 cases covering every month, weekday, 0000..9999 and large
binary years. Separately assembled the six archive files with nasm -felf64
in temporary storage and linked them with ld -shared -z noexecstack -z text.
Running ../../tests/time/calendar_test.py with that object and the legacy
argument passed 10,064 checks. No archived file was changed. Additional
targets: make size, make disasm and make clean.
