# Decimal checks with carry

The NASM projects/modulo97 library and [maintained x86 version](../../../x86_64/lib/modulo97/README.md)
supply the unsigned arithmetic, case-sensitive aliases and bounds.
This is historical checksum arithmetic for synthetic examples.

[libmodulo97.s](libmodulo97.s) exports four AAPCS64 routines.
Return a pair of unsigned words in x0 (result) and x1 (error flag).
Carry also reports the error to immediate assembly callers. Save any
needed argument registers before calling because x0 and x1 now carry
the result. The library uses x2–x4 and NZCV as scratch.

| Entry and alias | Input | Result and error |
|---|---|---|
| modulo97.checkLength / Modulo97.CheckLength | x0 expected length, x1 terminated string | Actual length, error on mismatch |
| modulo97.parseNumber / Modulo97.ParseNumber | x0 length, x1 ASCII span | Shift-add value, or first bad position starting at one |
| modulo97.calculate / Modulo97.Calculate | x0 unsigned dividend | Remainder 0 through 96, no error |
| modulo97.check / Modulo97.Check | x0 payload times 100 plus suffix | Expected raw remainder, error on mismatch |

The parser accepts 1–19 bytes. Other lengths fail at position one
without a read. Remainder zero uses suffix 00. No libc is required.

Run `make -j4 test-all` for listings, archive and shared builds plus
QEMU probes in release and debug modes. Each link passed 40,492
checks per mode covering both spellings, carry agreement, null input
with invalid lengths, malformed digits, unsigned limits and all 100
suffixes for each possible remainder.
