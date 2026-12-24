# =============================================================================
# Project:      asm-linux-maintenance
# File:         liblcg.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Congruential recurrence returning the high state word.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../seed.inc"

# No arguments. Update all 64 bits, then return the high 32 in a0.
# Clobbers a1–a4. Access to the single stream must be serialized.
    .global get_random_number
    .type   get_random_number, @function
get_random_number:
    lla     a1, seed
    ld      a0, 0(a1)
    li      a2, 69069
    li      a3, 362437
    .ifdef  full_product
    mulhu   a4, a0, a2              # Retain the full product lesson
    .endif
    mul     a0, a0, a2
    add     a0, a0, a3
    sd      a0, 0(a1)
    srli    a0, a0, 32
    ret
    .size   get_random_number, .-get_random_number

    .section .note.GNU-stack,"",@progbits
