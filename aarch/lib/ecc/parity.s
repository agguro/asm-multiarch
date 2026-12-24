// =============================================================================
// Project:      asm-linux-maintenance
// File:         parity.s
// Description:  XOR-fold a quadword as in Hacker's Delight, section 5.2, p. 98.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// parity64 and parity accept x0 and return its population modulo two in x0.
// Only x0 changes. After each fold the lower half represents both halves.
    .global parity64, parity
    .type   parity64, %function
    .type   parity, %function
parity64:
parity:
    eor     x0, x0, x0, lsr #32
    eor     x0, x0, x0, lsr #16
    eor     x0, x0, x0, lsr #8
    eor     x0, x0, x0, lsr #4
    eor     x0, x0, x0, lsr #2
    eor     x0, x0, x0, lsr #1
    and     x0, x0, #1
    ret
    .size   parity, .-parity
    .size   parity64, .-parity64

    .section .note.GNU-stack,"",%progbits
