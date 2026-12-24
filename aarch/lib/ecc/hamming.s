// =============================================================================
// Project:      asm-linux-maintenance
// File:         hamming.s
// Author:       Agguro, 2012 (original example)
// Description:  Encode four bits with Hamming checks and overall even parity.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// Source:       http://users.cis.fiu.edu/~downeyt/cop3402/hamming.html
// =============================================================================

    .section .text
    .p2align 2
// hamming84 takes the low nibble of w0. Return the zero-extended code
// in w0, seven-bit code in bits 7..1 and overall parity in bit zero.
// Clobbers w1 through w7 and NZCV. Positions count from one at the left.
    .global hamming84
    .type   hamming84, %function
hamming84:
    lsl     w0, w0, #28             // Feed data bits from the top
    mov     w1, #1
    mov     w2, wzr
.Lreserve:
    lsl     w2, w2, #1              // Reserve position p for its check
    subs    w3, w1, #1
    b.eq    .Lnext
.Ldata:
    adds    w0, w0, w0
    adc     w2, w2, w2              // Append p-1 data bits through carry
    subs    w3, w3, #1
    b.ne    .Ldata
.Lnext:
    lsl     w1, w1, #1
    cmp     w1, #8
    b.lo    .Lreserve

// For each p, collect p bits and skip p bits starting at position p.
// Keep the original placeholder word in w2 and fill the result in w0.
    mov     w0, w2
    mov     w1, #1
    mov     w7, #7
.Lposition:
    mov     w3, w1
    mov     w4, wzr
.Lcollect:
    mov     w5, w1
.Lbit:
    sub     w6, w7, w3
    lsr     w6, w2, w6
    eor     w4, w4, w6              // Low bit accumulates group parity
    add     w3, w3, #1
    subs    w5, w5, #1
    b.ne    .Lbit
    add     w3, w3, w1
    cmp     w3, #7
    b.ls    .Lcollect
    and     w4, w4, #1
    sub     w6, w7, w1
    lsl     w4, w4, w6
    orr     w0, w0, w4
    lsl     w1, w1, #1
    cmp     w1, #8
    b.lo    .Lposition

// Extend the seven-bit result with its parity so the full byte is even.
    eor     w1, w0, w0, lsr #4
    eor     w1, w1, w1, lsr #2
    eor     w1, w1, w1, lsr #1
    and     w1, w1, #1
    orr     w0, w1, w0, lsl #1
    ret
    .size   hamming84, .-hamming84

    .section .note.GNU-stack,"",%progbits
