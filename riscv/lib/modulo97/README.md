# Decimal checks with an error return

The NASM projects/modulo97 library and [maintained x86 version](../../../x86_64/lib/modulo97/README.md)
supply the unsigned arithmetic, case-sensitive aliases and bounds.
This is historical checksum arithmetic for synthetic examples.

[libmodulo97.s](libmodulo97.s) exports four LP64D routines.
Return a pair of unsigned words in a0 (result) and a1 (error flag).
The second word replaces the x86 carry result. The library uses
a2–a5 and t6 as scratch.

| Entry and alias | Input | Result and error |
|---|---|---|
| modulo97.checkLength / Modulo97.CheckLength | a0 expected length, a1 terminated string | Actual length, error on mismatch |
| modulo97.parseNumber / Modulo97.ParseNumber | a0 length, a1 ASCII span | Shift-add value, or first bad position starting at one |
| modulo97.calculate / Modulo97.Calculate | a0 unsigned dividend | Remainder 0 through 96, no error |
| modulo97.check / Modulo97.Check | a0 payload times 100 plus suffix | Expected raw remainder, error on mismatch |

The parser accepts 1–19 bytes. Other lengths fail at position one
without a read. Remainder zero uses suffix 00. No libc is required.

Run `make -j4 test-all` for listings, archive and shared builds plus
QEMU probes in release and debug modes. Each link passed 40,492
checks per mode covering both spellings, status and stack checks, null input
with invalid lengths, malformed digits, unsigned limits and all 100
suffixes for each possible remainder.
