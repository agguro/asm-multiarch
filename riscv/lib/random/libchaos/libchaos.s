# =============================================================================
# Project:      asm-linux-maintenance
# File:         libchaos.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Return a fixed 64-bit pattern to test provider interfaces.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Ignore the supplied seed in a0. This test double owns no state.
    .global init_entropy
    .type   init_entropy, @function
init_entropy:
    ret
    .size   init_entropy, .-init_entropy

# No arguments. The low word of a0 holds CAFEBABE, a0 the entire sentinel.
# No other register changes.
    .global get_random_number
    .type   get_random_number, @function
get_random_number:
    li      a0, 0xdeadbeefcafebabe
    ret
    .size   get_random_number, .-get_random_number

    .section .note.GNU-stack,"",@progbits
