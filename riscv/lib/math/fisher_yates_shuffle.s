# =============================================================================
# Project:      asm-linux-maintenance
# File:         fisher_yates_shuffle.s
# Description:  Perform descending Fisher-Yates with timestamp samples.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Shuffle a1 writable bytes at a0 in place. No access for lengths
# below two. No return value. Clobbers a2–a7, t0 and t6.
# Requires user access to the time CSR unless a test sample is supplied.
    .global fisher_yates_shuffle
    .type   fisher_yates_shuffle, @function
fisher_yates_shuffle:
    li      t6, 2
    bltu    a1, t6, .Ldone
    addi    a2, a1, -1
.Lstep:
    .ifdef  TEST_TICK
    li      a3, TEST_TICK
    .else
    rdtime  a3
    .endif
    srliw   a3, a3, 3               # Retain the original low-word sampling
    addi    a4, a2, 1               # j <= i permits self-swaps
    remu    a5, a3, a4
    add     t0, a0, a2
    add     a5, a0, a5
    lbu     a6, 0(t0)
    lbu     a7, 0(a5)
    sb      a7, 0(t0)
    sb      a6, 0(a5)
    addi    a2, a2, -1
    bne     a2, zero, .Lstep
.Ldone:
    ret
    .size   fisher_yates_shuffle, .-fisher_yates_shuffle

    .section .note.GNU-stack,"",@progbits
