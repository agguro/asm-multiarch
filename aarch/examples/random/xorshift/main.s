// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  George Marsaglia's xorshift example with a seed per draw.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../histogram.inc"
    .section .text
    .p2align 2
// The archive samples a fresh timestamp each time. No initial state.
    .type   initialize, %function
initialize:
    ret
    .size   initialize, .-initialize

// No arguments. Return the three shifted XORs in x0. Each step
// uses the result of its predecessor. The fixture clobbers x1–x2.
    .type   next_word, %function
next_word:
    .ifdef  fixture
    adr     x1, tick
    ldr     x2, [x1]
    ldr     x0, =0xfedcba9876543210
    add     x0, x0, x2
    add     x2, x2, #1
    str     x2, [x1]
    .else
    mrs     x0, cntvct_el0
    .endif
    eor     x0, x0, x0, lsl #13
    eor     x0, x0, x0, lsr #17
    eor     x0, x0, x0, lsl #5
    ret
    .size   next_word, .-next_word

    .ifdef  fixture
    .section .bss
    .balign 8
tick:
    .skip   8
    .endif
