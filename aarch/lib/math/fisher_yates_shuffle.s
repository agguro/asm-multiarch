// =============================================================================
// Project:      asm-linux-maintenance
// File:         fisher_yates_shuffle.s
// Description:  Perform descending Fisher-Yates with timestamp samples.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Shuffle x1 writable bytes at x0 in place. No access for lengths
// below two. No return value. Clobbers x2–x7 and NZCV.
// Requires user access to CNTVCT_EL0 unless a test sample is supplied.
    .global fisher_yates_shuffle
    .type   fisher_yates_shuffle, %function
fisher_yates_shuffle:
    cmp     x1, #2
    b.lo    .Ldone
    sub     x2, x1, #1
.Lstep:
    .ifdef  TEST_TICK
    mov     w3, #TEST_TICK
    .else
    mrs     x3, cntvct_el0
    .endif
    lsr     w3, w3, #3              // Retain the original low-word sampling
    add     x4, x2, #1              // j <= i permits self-swaps
    udiv    x5, x3, x4
    msub    x5, x5, x4, x3
    ldrb    w6, [x0, x2]
    ldrb    w7, [x0, x5]
    strb    w7, [x0, x2]
    strb    w6, [x0, x5]
    subs    x2, x2, #1
    b.ne    .Lstep
.Ldone:
    ret
    .size   fisher_yates_shuffle, .-fisher_yates_shuffle

    .section .note.GNU-stack,"",%progbits
