# =============================================================================
# Project:      asm-linux-maintenance
# File:         libpyfunctions.s
# Author:       agguro (original Python example)
# Description:  Compare saved frames with and without a GOT calculation.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2

# Input a0 is an unsigned 64-bit value. Return its square modulo 2^64
# in a0. Preserve other integer registers. No external calls or errors.
    .global square
    .type   square, @function
square:
    .cfi_startproc
    addi    sp, sp, -32
    .cfi_def_cfa_offset 32
    sd      ra, 24(sp)
    .cfi_offset ra, -8
    sd      s0, 16(sp)
    .cfi_offset s0, -16
    sd      s1, 8(sp)
    .cfi_offset s1, -24
    addi    s0, sp, 32
    .if     WITH_GOT
    lla     s1, _GLOBAL_OFFSET_TABLE_   # Demonstrate the base without using gp.
    .endif
    mul     a0, a0, a0
    ld      s1, 8(sp)
    .cfi_restore s1
    ld      s0, 16(sp)
    .cfi_restore s0
    ld      ra, 24(sp)
    .cfi_restore ra
    addi    sp, sp, 32
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   square, .-square

    .section .note.GNU-stack,"",@progbits
