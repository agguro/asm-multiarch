# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2bin_uint64.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Convert 64 bits of valid packed decimal to unsigned binary.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Read the low 64 bits of a0, returning the unsigned integer in a0.
# Clobbers a2–a5. No validation or memory writes.
    .global bcd2bin_uint64
    .type   bcd2bin_uint64, @function
bcd2bin_uint64:
    mv      a2, a0
    .set    FIRST_GROUP, 1
# Bring successive high nibbles to the bottom. Two shifted additions
# implement accumulator times ten plus digit, without a multiply.
    .rept   2
    li      a0, 0
    .rept   8
    srli    a3, a2, 60
    slli    a2, a2, 4
    slli    a5, a0, 2
    add     a0, a0, a5
    slli    a0, a0, 1
    add     a0, a0, a3
    .endr
# Retain the first group while the second reuses a0.
    .if     FIRST_GROUP
    mv      a4, a0
    .set    FIRST_GROUP, 0
    .endif
    .endr
    li      a5, 100000000
    mul     a4, a4, a5
    add     a0, a0, a4
    ret
    .size   bcd2bin_uint64, .-bcd2bin_uint64

    .section .note.GNU-stack,"",@progbits
