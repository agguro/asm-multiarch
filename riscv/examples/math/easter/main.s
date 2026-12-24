# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Print Gregorian Easter dates by the archive epact method.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    first_year, 1583
    .equ    last_year, 3000

    .section .data
    .balign 2
date:
    .ascii  "00/00/0000\n"
date_end:

    .section .text
    .p2align 2
# Linux entry. Print one DD/MM/YYYY line per year. Exit 1 on write error.
    .global _start
    .type   _start, @function
_start:
    li      s1, first_year
    lla     s2, date
.Lyear:
    mv      a0, s1
    call    easter
    mv      s3, a1
    call    pair
    sh      a0, 0(s2)
    mv      a0, s3
    call    pair
    sb      a0, 3(s2)
    srli    a0, a0, 8
    sb      a0, 4(s2)
    li      a2, 100
    divu    a0, s1, a2
    remu    s3, s1, a2
    call    pair
    sh      a0, 6(s2)
    mv      a0, s3
    call    pair
    sh      a0, 8(s2)
    li      a0, STDOUT
    mv      a1, s2
    lla     a2, date_end
    sub     a2, a2, s2
    call    write_span
    bltz    a0, .Lbad
    addi    s1, s1, 1
    li      t6, last_year
    bleu    s1, t6, .Lyear
    mv      a0, zero
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# pair takes 0 through 99 in a0. Return ASCII tens in the low byte
# and units in the next byte of a0. Clobber a0-a2 and t0.
    .type   pair, @function
pair:
    li      a1, 10
    divu    a2, a0, a1
    remu    a0, a0, a1
    slli    t0, a0, 8
    or      a0, a2, t0
    li      a1, 0x3030
    add     a0, a0, a1
    ret
    .size   pair, .-pair

# easter takes Gregorian year A in a0, 1583 through 3000.
# Return day a0 and month a1. Clobber a0-a7, t0 and t6.
    .type   easter, @function
easter:
    li      a1, 19
    remu    a2, a0, a1
    addi    a2, a2, 1               # Golden number G = A mod 19 + 1
    li      a1, 100
    divu    a3, a0, a1
    addi    a3, a3, 1               # Century C = floor(A/100) + 1
    slli    t0, a3, 1
    add     a4, a3, t0
    srli    a4, a4, 2
    addi    a4, a4, -12             # Solar X = floor(3C/4) - 12
    li      a5, 5
    slli    t0, a3, 3
    add     a5, a5, t0
    li      a1, 25
    divu    a5, a5, a1
    addi    a5, a5, -5              # Lunar Y = floor((8C+5)/25) - 5
    slli    t0, a0, 2
    add     a6, a0, t0
    srli    a6, a6, 2
    addi    a6, a6, -10
    sub     a6, a6, a4              # Sunday offset Z = floor(5A/4) - 10 - X
    li      a1, 11
    mul     a7, a2, a1
    add     a7, a7, a5
    addi    a7, a7, 20
    sub     a7, a7, a4
    li      a1, 30
    remu    a7, a7, a1          # Epact (11G + 20 + Y - X) mod 30
    li      t6, 24
    beq     a7, t6, .Ladjust
    li      t6, 25
    bne     a7, t6, .Lmoon
    li      t6, 11
    bleu    a2, t6, .Lmoon
.Ladjust:
    addi    a7, a7, 1
.Lmoon:
    li      a0, 44
    sub     a0, a0, a7
    li      t6, 21
    bgeu    a0, t6, .Lsunday
    addi    a0, a0, 30              # Full moon on or after March 21
.Lsunday:
    add     a6, a6, a0
    li      a1, 7
    remu    a6, a6, a1
    addi    a0, a0, 7
    sub     a0, a0, a6              # Always advance to the next Sunday
    li      a1, 3
    li      t6, 31
    bleu    a0, t6, .Ldone
    addi    a0, a0, -31
    addi    a1, a1, 1
.Ldone:
    ret
    .size   easter, .-easter

    .section .note.GNU-stack,"",@progbits
