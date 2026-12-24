# =============================================================================
# Project:      asm-linux-maintenance
# File:         libmodulo97.s
# Description:  Decimal scanning, shift-add parsing and raw modulo 97 checks.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Return value in a0 and error (0 or 1) in a1.
# Clobbers a0–a5 and t6. No writes to input strings.

# a0 expected length, a1 NUL-terminated string. Always report actual
# length, even when the expected count is shorter than the input.
    .global modulo97.checkLength
    .type   modulo97.checkLength, @function
modulo97.checkLength:
    li      a2, 0
.Lscan:
    add     a3, a1, a2
    lbu     a3, 0(a3)
    beqz    a3, .Llength
    addi    a2, a2, 1
    j       .Lscan
.Llength:
    xor     a1, a0, a2
    snez    a1, a1
    mv      a0, a2
    ret
    .size   modulo97.checkLength, .-modulo97.checkLength

# a0 byte count, a1 decimal span. Report the first bad position
# starting at one. Reject lengths outside 1–19 before dereferencing.
    .global modulo97.parseNumber
    .type   modulo97.parseNumber, @function
modulo97.parseNumber:
    li      a2, 0
    li      a3, 0
    addi    a4, a0, -1
    li      t6, 18
    bgtu    a4, t6, .Linvalid
.Ldigit:
    add     a4, a1, a2
    lbu     a4, 0(a4)
    addi    a4, a4, -'0'
    li      t6, 9
    bgtu    a4, t6, .Linvalid
    slli    a5, a3, 2
    add     a3, a3, a5              # Five times the previous prefix
    slli    a3, a3, 1
    add     a3, a3, a4
    addi    a2, a2, 1
    bltu    a2, a0, .Ldigit
    mv      a0, a3
    li      a1, 0
    ret
.Linvalid:
    addi    a0, a2, 1
    li      a1, 1
    ret
    .size   modulo97.parseNumber, .-modulo97.parseNumber

# a0 unsigned dividend. Return a remainder between zero and 96.
    .global modulo97.calculate
    .type   modulo97.calculate, @function
modulo97.calculate:
.Lcalculate:
    li      a2, 97
    remu    a0, a0, a2
    li      a1, 0
    ret
    .size   modulo97.calculate, .-modulo97.calculate

# Split a0 into payload and two-digit suffix. Return the expected
# raw suffix and signal mismatch. Remainder zero means suffix 00.
    .global modulo97.check
    .type   modulo97.check, @function
modulo97.check:
    li      a2, 100
    divu    a3, a0, a2
    remu    a4, a0, a2
    addi    sp, sp, -16
    sd      a4, 0(sp)
    sd      ra, 8(sp)
    mv      a0, a3
    call    .Lcalculate
    ld      a4, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    xor     a1, a0, a4
    snez    a1, a1
    ret
    .size   modulo97.check, .-modulo97.check

# Retain the alternative capitalization in the basics collection.
    .global Modulo97.CheckLength, Modulo97.ParseNumber
    .global Modulo97.Calculate, Modulo97.Check
    .set    Modulo97.CheckLength, modulo97.checkLength
    .set    Modulo97.ParseNumber, modulo97.parseNumber
    .set    Modulo97.Calculate, modulo97.calculate
    .set    Modulo97.Check, modulo97.check

    .section .note.GNU-stack,"",@progbits
