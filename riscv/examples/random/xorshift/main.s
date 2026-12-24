# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  George Marsaglia's xorshift example with a seed per draw.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../histogram.inc"
    .section .text
    .p2align 2
# The archive samples a fresh timestamp each time. No initial state.
    .type   initialize, @function
initialize:
    ret
    .size   initialize, .-initialize

# No arguments. Return the three shifted XORs in a0. Each step
# uses the result of its predecessor. Clobbers t0 and, in fixture mode, a1–a2.
    .type   next_word, @function
next_word:
    .ifdef  fixture
    lla     a1, tick
    ld      a2, 0(a1)
    li      a0, 0xfedcba9876543210
    add     a0, a0, a2
    addi    a2, a2, 1
    sd      a2, 0(a1)
    .else
    rdtime  a0
    .endif
    slli    t0, a0, 13
    xor     a0, a0, t0
    srli    t0, a0, 17
    xor     a0, a0, t0
    slli    t0, a0, 5
    xor     a0, a0, t0
    ret
    .size   next_word, .-next_word

    .ifdef  fixture
    .section .bss
    .balign 8
tick:
    .skip   8
    .endif
