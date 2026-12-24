# =============================================================================
# Project:      asm-linux-maintenance
# File:         popcount.s
# Description:  Count selected bits in parallel using integer registers.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 value, a1 zero selects clear bits and any other value selects ones.
# Return 0–64 in a0. Clobbers a2 and t0. No SIMD requirement.
    .global popcount
    .type   popcount, @function
popcount:
    bnez    a1, .Lcount
    not     a0, a0
.Lcount:
    srli    a2, a0, 1
    li      t0, 0x5555555555555555
    and     a2, a2, t0
    sub     a0, a0, a2              # Each two-bit group now holds its count
    srli    a2, a0, 2
    li      t0, 0x3333333333333333
    and     a2, a2, t0
    and     a0, a0, t0
    add     a0, a0, a2
    srli    a2, a0, 4
    add     a0, a0, a2
    li      t0, 0x0f0f0f0f0f0f0f0f
    and     a0, a0, t0
    li      a2, 0x0101010101010101
    mul     a0, a0, a2              # Top byte accumulates all byte counts
    srli    a0, a0, 56
    ret
    .size   popcount, .-popcount

    .section .note.GNU-stack,"",@progbits
