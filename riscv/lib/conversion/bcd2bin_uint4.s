# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2bin_uint4.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Convert 4 bits of valid packed decimal to unsigned binary.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Read the low 4 bits of a0, returning the unsigned integer in a0.
# No other clobbers.
    .global bcd2bin_uint4
    .type   bcd2bin_uint4, @function
bcd2bin_uint4:
    andi    a0, a0, 15
    ret
    .size   bcd2bin_uint4, .-bcd2bin_uint4

    .section .note.GNU-stack,"",@progbits
