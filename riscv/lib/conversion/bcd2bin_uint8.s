# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2bin_uint8.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Convert 8 bits of valid packed decimal to unsigned binary.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Read the low 8 bits of a0, returning the unsigned integer in a0.
# Clobbers a2–a5. No validation or memory writes.
    .global bcd2bin_uint8
    .type   bcd2bin_uint8, @function
bcd2bin_uint8:
    srli    a2, a0, 4
    andi    a2, a2, 15
    andi    a0, a0, 15
    slli    a3, a2, 2
    add     a2, a2, a3       # Five tens, doubled below
    slli    a2, a2, 1
    add     a0, a0, a2
    ret
    .size   bcd2bin_uint8, .-bcd2bin_uint8

    .section .note.GNU-stack,"",@progbits
