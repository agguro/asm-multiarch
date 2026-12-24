// =============================================================================
// Project:      asm-linux-maintenance
// File:         libmodulo97.s
// Description:  Decimal scanning, shift-add parsing and raw modulo 97 checks.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Return value in x0 and error (0 or 1) in x1, mirrored in carry.
// The register pair is usable from AAPCS64 callers without reading
// flags. Clobbers x0–x5 and NZCV. No writes to input strings.

// x0 expected length, x1 NUL-terminated string. Always report actual
// length, even when the expected count is shorter than the input.
    .global modulo97.checkLength
    .type   modulo97.checkLength, %function
modulo97.checkLength:
    mov     x2, #0
.Lscan:
    ldrb    w3, [x1, x2]
    cbz     w3, .Llength
    add     x2, x2, #1
    b       .Lscan
.Llength:
    cmp     x2, x0
    mov     x0, x2
    cset    x1, ne
    cmp     x1, #1
    ret
    .size   modulo97.checkLength, .-modulo97.checkLength

// x0 byte count, x1 decimal span. Report the first bad position
// starting at one. Reject lengths outside 1–19 before dereferencing.
    .global modulo97.parseNumber
    .type   modulo97.parseNumber, %function
modulo97.parseNumber:
    mov     x2, #0
    mov     x3, #0
    sub     x4, x0, #1
    cmp     x4, #18
    b.hi    .Linvalid
.Ldigit:
    ldrb    w4, [x1, x2]
    sub     w4, w4, #'0'
    cmp     w4, #9
    b.hi    .Linvalid
    add     x3, x3, x3, lsl #2      // Five times the previous prefix
    add     x3, x4, x3, lsl #1
    add     x2, x2, #1
    cmp     x2, x0
    b.lo    .Ldigit
    mov     x0, x3
    mov     x1, #0
    cmp     x1, #1
    ret
.Linvalid:
    add     x0, x2, #1
    mov     x1, #1
    cmp     x1, #1
    ret
    .size   modulo97.parseNumber, .-modulo97.parseNumber

// x0 unsigned dividend. Return a remainder between zero and 96.
    .global modulo97.calculate
    .type   modulo97.calculate, %function
modulo97.calculate:
.Lcalculate:
    mov     x2, #97
    udiv    x3, x0, x2
    msub    x0, x3, x2, x0
    mov     x1, #0
    cmp     x1, #1
    ret
    .size   modulo97.calculate, .-modulo97.calculate

// Split x0 into payload and two-digit suffix. Return the expected
// raw suffix and signal mismatch. Remainder zero means suffix 00.
    .global modulo97.check
    .type   modulo97.check, %function
modulo97.check:
    mov     x2, #100
    udiv    x3, x0, x2
    msub    x4, x3, x2, x0
    stp     x4, x30, [sp, #-16]!
    mov     x0, x3
    bl      .Lcalculate
    ldp     x4, x30, [sp], #16
    cmp     x4, x0
    cset    x1, ne
    cmp     x1, #1
    ret
    .size   modulo97.check, .-modulo97.check

// Retain the alternative capitalization in the basics collection.
    .global Modulo97.CheckLength, Modulo97.ParseNumber
    .global Modulo97.Calculate, Modulo97.Check
    .set    Modulo97.CheckLength, modulo97.checkLength
    .set    Modulo97.ParseNumber, modulo97.parseNumber
    .set    Modulo97.Calculate, modulo97.calculate
    .set    Modulo97.Check, modulo97.check

    .section .note.GNU-stack,"",%progbits
