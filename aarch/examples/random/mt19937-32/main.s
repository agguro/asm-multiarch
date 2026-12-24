// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Agguro (2013), historical 32-bit Mersenne Twister demonstration.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// Source:       http://www.math.sci.hiroshima-u.ac.jp/~m-mat/MT/emt.html
// =============================================================================

    .equ    state_size, 624
    .equ    displacement, 397
    .equ    multiplier, 0x6c078965
    .equ    matrix, 0x9908b0df
    .equ    mask_b, 0x9d2c5680
    .equ    mask_c, 0xefc60000
    .include "../mt_report.inc"

// Expand w0 into 624 dwords, reset index and twist once. These
// single-instance routines may change x0–x10 and NZCV.
    .type   Initialize, %function
Initialize:
    adr     x1, index
    str     wzr, [x1]
    adr     x1, state
    str     w0, [x1]
    mov     w2, #1
    ldr     w3, =multiplier
.Lseed:
    eor     w0, w0, w0, lsr #30
    madd    w0, w0, w3, w2
    str     w0, [x1, x2, lsl #2]
    add     w2, w2, #1
    cmp     w2, #state_size
    b.lo    .Lseed
    b       GenerateNumbers
    .size   Initialize, .-Initialize

// Twist in place. Wrapped indices read the newly updated words.
// Keep the historical 31-bit state mask after mixing.
    .type   GenerateNumbers, %function
GenerateNumbers:
    adr     x1, state
    mov     w2, #0
    mov     w3, #state_size
    ldr     w4, =matrix
.Ltwist:
    ldr     w5, [x1, x2, lsl #2]
    add     w6, w2, #1
    udiv    w7, w6, w3
    msub    w6, w7, w3, w6
    ldr     w6, [x1, x6, lsl #2]
    bfi     w5, w6, #0, #31
    add     w6, w2, #displacement
    udiv    w7, w6, w3
    msub    w6, w7, w3, w6
    ldr     w0, [x1, x6, lsl #2]
    tbz     w5, #0, .Leven
    eor     w0, w0, w4
.Leven:
    eor     w0, w0, w5, lsr #1
    and     w0, w0, #0x7fffffff
    str     w0, [x1, x2, lsl #2]
    add     w2, w2, #1
    cmp     w2, w3
    b.lo    .Ltwist
    ret
    .size   GenerateNumbers, .-GenerateNumbers

// Return the next tempered 31-bit result in w0. Index zero triggers
// a twist even on the first extraction immediately after Initialize.
    .type   ExtractNumber, %function
ExtractNumber:
    adr     x9, index
    ldr     w10, [x9]
    cbnz    w10, .Lread
    str     x30, [sp, #-16]!
    bl      GenerateNumbers         // Uses only x0–x7
    ldr     x30, [sp], #16
.Lread:
    adr     x1, state
    ldr     w0, [x1, x10, lsl #2]
    add     w10, w10, #1
    cmp     w10, #state_size
    csel    w10, w10, wzr, lo
    str     w10, [x9]
    eor     w0, w0, w0, lsr #11
    ldr     w2, =mask_b
    and     w2, w2, w0, lsl #7
    eor     w0, w0, w2
    ldr     w2, =mask_c
    and     w2, w2, w0, lsl #15
    eor     w0, w0, w2
    eor     w0, w0, w0, lsr #18
    and     w0, w0, #0x7fffffff
    ret
    .size   ExtractNumber, .-ExtractNumber

    .include "../mt_decimal.inc"
