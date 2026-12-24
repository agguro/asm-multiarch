# =============================================================================
# Project:      asm-linux-maintenance
# File:         nlz_bisect.s
# Description:  Leading-zero bisection from Hacker's Delight, second edition.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2

# Unsigned a0 enters, leading zero count 0..64 leaves in a0.
# Clobber t0-t3. No memory access or error return.
    .global nlz_bisect
    .type   nlz_bisect, @function
nlz_bisect:
    mv      t0, a0
    li      t1, 2
    bltu    t1, t0, .Lsearch
    li      a0, 64
    sub     a0, a0, t0
    ret
.Lsearch:
    li      a0, 0
    li      t1, 32
    li      t2, -1
    slli    t2, t2, 32
.Lhalf:
    and     t3, t0, t2
    bnez    t3, .Lreduce
    sll     t0, t0, t1              # Discard only a known zero prefix.
    add     a0, a0, t1
.Lreduce:
    srli    t1, t1, 1
    sll     t2, t2, t1
    bnez    t1, .Lhalf
    ret
    .size   nlz_bisect, .-nlz_bisect

    .section .note.GNU-stack,"",@progbits
