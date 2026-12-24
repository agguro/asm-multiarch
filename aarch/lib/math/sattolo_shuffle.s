// =============================================================================
// Project:      asm-linux-maintenance
// File:         sattolo_shuffle.s
// Description:  Produce a single cycle using strictly earlier positions.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Shuffle x1 writable bytes at x0 in place. No access for lengths
// below two. No return value. Clobbers x2–x7 and NZCV.
// Requires user access to CNTVCT_EL0 unless a test sample is supplied.
    .global sattolo_shuffle
    .type   sattolo_shuffle, %function
sattolo_shuffle:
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
    mov     x4, x2                  // j < i forces one cycle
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
    .size   sattolo_shuffle, .-sattolo_shuffle

    .section .note.GNU-stack,"",%progbits
