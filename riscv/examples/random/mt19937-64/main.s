# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Agguro's timed MT19937-64 adaptation and the array-seeded demo.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# Source:       http://www.math.hiroshima-u.ac.jp/~m-mat/MT/emt.html
# =============================================================================

    .equ    state_size, 312
    .ifdef  wide
    .include "../mt_report.inc"

# Take the seed in a0. Perform the subtree's extra twist before
# timing begins, leaving the index ready to twist at first extraction.
    .type   Initialize, @function
Initialize:
    addi    sp, sp, -16
    sd      ra, 0(sp)
    call    init_genrand64
    ld      ra, 0(sp)
    addi    sp, sp, 16
    j       GenerateNumbers
    .size   Initialize, .-Initialize
    .include "../mt_decimal.inc"
    .else
    .include "array.inc"
    .endif
    .include "engine.inc"
