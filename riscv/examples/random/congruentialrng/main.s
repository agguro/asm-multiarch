# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  George Marsaglia's congruential generator with quadword state.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../histogram.inc"
    .section .bss
    .balign 8
seed:
    .skip   8
    .section .text
    .p2align 2
# Read the time counter once or use the fixed reference seed.
    .type   initialize, @function
initialize:
    .ifdef  fixture
    li      a0, 0xfedcba9876543210
    .else
    rdtime  a0
    .endif
    lla     a1, seed
    sd      a0, 0(a1)
    ret
    .size   initialize, .-initialize

# Return the complete updated state in a0. Only the low product
# contributes to the recurrence modulo 2^64. Clobbers a1–a4.
    .type   next_word, @function
next_word:
    lla     a1, seed
    ld      a0, 0(a1)
    li      a2, 69069
    mulhu   a4, a0, a2
    mul     a0, a0, a2
    li      a3, 362437
    add     a0, a0, a3
    sd      a0, 0(a1)
    ret
    .size   next_word, .-next_word
