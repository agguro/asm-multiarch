// =============================================================================
// Project:      asm-linux-maintenance
// File:         nlz.s
// Description:  Count leading zeros by propagating the highest set bit.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// x0 unsigned word to leading zero count in x0. Zero gives 64.
// Tail-call popcount for the remaining clear bits. Clobbers x1, x2, NZCV.
    .global nlz
    .type   nlz, %function
nlz:
    .irp    distance, 1, 2, 4, 8, 16, 32
    orr     x0, x0, x0, lsr #\distance
    .endr
    mov     x1, #0
    b       popcount
    .size   nlz, .-nlz

    .section .note.GNU-stack,"",%progbits
