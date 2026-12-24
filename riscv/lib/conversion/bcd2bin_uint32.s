# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2bin_uint32.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Convert 32 bits of valid packed decimal to unsigned binary.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Read the low 32 bits of a0, returning the unsigned integer in a0.
# Clobbers a2–a5. No validation or memory writes.
    .global bcd2bin_uint32
    .type   bcd2bin_uint32, @function
bcd2bin_uint32:
    slli    a2, a0, 32
# Bring successive high nibbles to the bottom. Two shifted additions
# implement accumulator times ten plus digit, without a multiply.
    .rept   1
    li      a0, 0
    .rept   8
    srli    a3, a2, 60
    slli    a2, a2, 4
    slli    a5, a0, 2
    add     a0, a0, a5
    slli    a0, a0, 1
    add     a0, a0, a3
    .endr
    .endr
    ret
    .size   bcd2bin_uint32, .-bcd2bin_uint32

    .section .note.GNU-stack,"",@progbits
