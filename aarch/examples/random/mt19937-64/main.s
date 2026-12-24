// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Agguro's timed MT19937-64 adaptation and the array-seeded demo.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// Source:       http://www.math.hiroshima-u.ac.jp/~m-mat/MT/emt.html
// =============================================================================

    .equ    state_size, 312
    .ifdef  wide
    .include "../mt_report.inc"

// Take the seed in x0. Perform the subtree's extra twist before
// timing begins, leaving the index ready to twist at first extraction.
    .type   Initialize, %function
Initialize:
    str     x30, [sp, #-16]!
    bl      init_genrand64
    ldr     x30, [sp], #16
    b       GenerateNumbers
    .size   Initialize, .-Initialize
    .include "../mt_decimal.inc"
    .else
    .include "array.inc"
    .endif
    .include "engine.inc"
