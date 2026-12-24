// =============================================================================
// Project:      asm-linux-maintenance
// File:         bcd_x87.s
// Description:  Exchange signed integers with the ten-byte x87 decimal format.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Both routines take source x0 and destination x1, possibly unaligned.
// Only valid digits and magnitudes below 10^18 are supported. Integer
// operations leave floating-point state untouched. No register result.

// Read nine packed digit pairs from high to low, followed logically
// by the sign. Store a signed 64-bit integer. Clobbers x2–x7 and NZCV.
    .global fpubcdtohex
    .type   fpubcdtohex, %function
fpubcdtohex:
    mov     x2, #0
    mov     x3, #9
    mov     x4, #10
    ldrb    w5, [x0, #9]
.Lpair:
    sub     x3, x3, #1
    ldrb    w6, [x0, x3]
    lsr     w7, w6, #4
    and     w6, w6, #15
    madd    x2, x2, x4, x7
    madd    x2, x2, x4, x6
    cbnz    x3, .Lpair
    tst     w5, #128
    cneg    x2, x2, ne              // Both signed zeros decode to zero
    str     x2, [x1]
    ret
    .size   fpubcdtohex, .-fpubcdtohex

// Convert the absolute signed quadword using the reciprocal encoder.
// The high limb needs only one byte. Preserve sign and destination
// across the call. Clobbers AAPCS64 volatile state.
    .global fpuhextobcd
    .type   fpuhextobcd, %function
fpuhextobcd:
    ldr     x0, [x0]
    lsr     x2, x0, #56
    and     w2, w2, #128
    cmp     x0, #0
    cneg    x0, x0, mi
    stp     x1, x30, [sp, #-32]!
    str     w2, [sp, #16]
    bl      bin2bcd_uint64
    ldr     w2, [sp, #16]
    ldp     x3, x30, [sp], #32
    str     x0, [x3]
    strb    w1, [x3, #8]
    strb    w2, [x3, #9]
    ret
    .size   fpuhextobcd, .-fpuhextobcd

    .section .note.GNU-stack,"",%progbits
