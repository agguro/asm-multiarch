// =============================================================================
// Project:      asm-linux-maintenance
// File:         bin2bcdP.s
// Author:       Aguas Guerreiro Roberto (agguro), original byte and dword paths
// Description:  Convert unsigned integers to packed decimal in registers.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// All entries take the low source bits in x0. Units occupy the low
// nibble of x0. Only uint64 returns additional digits in x1.
// Leaf routines may change x0–x5 and NZCV.
    .global bin2bcdP_uint4
    .type   bin2bcdP_uint4, %function
bin2bcdP_uint4:
    and     w0, w0, #15
    add     w1, w0, #6              // Skip the six unused digit codes
    cmp     w0, #10
    csel    w0, w1, w0, hs
    ret
    .size   bin2bcdP_uint4, .-bin2bcdP_uint4

// The leading digit stays below five until the last shift. Correct
// each lower digit separately before appending the next input bit.
    .macro  small bits, digits
    .global bin2bcdP_uint\bits
    .type   bin2bcdP_uint\bits, %function
bin2bcdP_uint\bits:
    lsl     w1, w0, #(32-\bits)
    mov     w0, #0
    .rept   \bits
    .set    .Lpos, 0
    .rept   \digits
    ubfx    w2, w0, #.Lpos, #4
    cmp     w2, #5
    add     w2, w0, #(3 << .Lpos)
    csel    w0, w2, w0, hs
    .set    .Lpos, .Lpos+4
    .endr
    adds    w1, w1, w1
    adc     w0, w0, w0
    .endr
    ret
    .size   bin2bcdP_uint\bits, .-bin2bcdP_uint\bits
    .endm
    small   8, 2
    small   16, 4

// Visit nine digits by rotation. Restore their positions before
// transferring the high source bit through carry.
    .global bin2bcdP_dword
    .type   bin2bcdP_dword, %function
bin2bcdP_dword:
    mov     w1, w0
    mov     x0, #0
    .rept   32
    .rept   9
    and     w2, w0, #15
    cmp     w2, #5
    add     x2, x0, #3
    csel    x0, x2, x0, hs
    ror     x0, x0, #4
    .endr
    ror     x0, x0, #28
    adds    w1, w1, w1
    adc     x0, x0, x0
    .endr
    ret
    .size   bin2bcdP_dword, .-bin2bcdP_dword

// Adding three sets bit three exactly for digits 5–9. Scale those
// isolated bits back down to a correction of three per affected digit.
    .global bin2bcdP_uint64
    .type   bin2bcdP_uint64, %function
bin2bcdP_uint64:
    mov     x2, x0
    mov     x0, #0
    mov     x1, #0
    mov     w3, #64
    mov     x4, #0x3333333333333333
.Lbit:
    .irp    limb, x0, x1
    add     x5, \limb, x4
    and     x5, x5, #0x8888888888888888
    add     \limb, \limb, x5, lsr #2
    add     \limb, \limb, x5, lsr #3
    .endr
    adds    x2, x2, x2
    adcs    x0, x0, x0
    adc     x1, x1, x1
    subs    w3, w3, #1
    b.ne    .Lbit
    ret
    .size   bin2bcdP_uint64, .-bin2bcdP_uint64

    .section .note.GNU-stack,"",%progbits
