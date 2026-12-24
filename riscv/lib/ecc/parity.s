# =============================================================================
# Project:      asm-linux-maintenance
# File:         parity.s
# Description:  XOR-fold a quadword as in Hacker's Delight, section 5.2, p. 98.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# parity64 and parity accept a0 and return its population modulo two in a0.
# Clobbers t0. After each fold the lower half represents both halves.
    .global parity64, parity
    .type   parity64, @function
    .type   parity, @function
parity64:
parity:
    srli    t0, a0, 32
    xor     a0, a0, t0
    srli    t0, a0, 16
    xor     a0, a0, t0
    srli    t0, a0, 8
    xor     a0, a0, t0
    srli    t0, a0, 4
    xor     a0, a0, t0
    srli    t0, a0, 2
    xor     a0, a0, t0
    srli    t0, a0, 1
    xor     a0, a0, t0
    andi    a0, a0, 1
    ret
    .size   parity, .-parity
    .size   parity64, .-parity64

    .section .note.GNU-stack,"",@progbits
