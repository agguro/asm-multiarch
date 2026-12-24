# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2bin_uint16.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Convert 16 bits of valid packed decimal to unsigned binary.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Read the low 16 bits of a0, returning the unsigned integer in a0.
# Clobbers a2–a5. No validation or memory writes.
    .global bcd2bin_uint16
    .type   bcd2bin_uint16, @function
bcd2bin_uint16:
    slli    a2, a0, 48
# Bring successive high nibbles to the bottom. Two shifted additions
# implement accumulator times ten plus digit, without a multiply.
    .rept   1
    li      a0, 0
    .rept   4
    srli    a3, a2, 60
    slli    a2, a2, 4
    slli    a5, a0, 2
    add     a0, a0, a5
    slli    a0, a0, 1
    add     a0, a0, a3
    .endr
    .endr
    ret
    .size   bcd2bin_uint16, .-bcd2bin_uint16

    .section .note.GNU-stack,"",@progbits
