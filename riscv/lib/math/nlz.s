# =============================================================================
# Project:      asm-linux-maintenance
# File:         nlz.s
# Description:  Count leading zeros by propagating the highest set bit.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 unsigned word to leading zero count in a0. Zero gives 64.
# Tail-call popcount for the remaining clear bits. Clobbers a1, a2, t0 and t1.
    .global nlz
    .type   nlz, @function
nlz:
    .irp    distance, 1, 2, 4, 8, 16, 32
    srli    t0, a0, \distance
    or      a0, a0, t0
    .endr
    li      a1, 0
    tail    popcount
    .size   nlz, .-nlz

    .section .note.GNU-stack,"",@progbits
