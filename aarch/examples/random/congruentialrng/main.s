// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  George Marsaglia's congruential generator with quadword state.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../histogram.inc"
    .section .bss
    .balign 8
seed:
    .skip   8
    .section .text
    .p2align 2
// Read the virtual counter once or use the fixed reference seed.
    .type   initialize, %function
initialize:
    .ifdef  fixture
    ldr     x0, =0xfedcba9876543210
    .else
    mrs     x0, cntvct_el0
    .endif
    adr     x1, seed
    str     x0, [x1]
    ret
    .size   initialize, .-initialize

// Return the complete updated state in x0. Only the low product
// contributes to the recurrence modulo 2^64. Clobbers x1–x4.
    .type   next_word, %function
next_word:
    adr     x1, seed
    ldr     x0, [x1]
    ldr     x2, =69069
    umulh   x4, x0, x2
    mul     x0, x0, x2
    ldr     x3, =362437
    add     x0, x0, x3
    str     x0, [x1]
    ret
    .size   next_word, .-next_word
