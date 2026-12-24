// =============================================================================
// Project:      asm-linux-maintenance
// File:         bin2bcd.s
// Author:       Aguas Guerreiro Roberto (agguro), original scalar and SIMD paths
// Description:  Reciprocal extraction and historical byte double dabble.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Read low source bits of x0, return units in the low nibble of x0.
// The 64-bit entry returns the upper four digits in x1. The dotted
// unpacked entry uses byte spacing. Clobbers x0–x7 and NZCV.
    .global bin2bcd_uint4
    .type   bin2bcd_uint4, %function
bin2bcd_uint4:
    and     w0, w0, #15
    add     w1, w0, #6
    tst     w1, #16                 // Did the correction produce a ten?
    csel    w0, w1, w0, ne
    ret
    .size   bin2bcd_uint4, .-bin2bcd_uint4

// Extract units and tens using the reciprocal of ten scaled by 2^35.
    .global bin2bcd_uint8
    .type   bin2bcd_uint8, %function
bin2bcd_uint8:
    uxtb    w1, w0
    mov     w2, #0xcccccccc
    add     w2, w2, #1
    mov     w3, #10
    mov     w0, #0
    .irp    pos, 0, 4
    umull   x4, w1, w2
    lsr     x4, x4, #35
    msub    w5, w4, w3, w1
    orr     w0, w0, w5, lsl #\pos
    mov     w1, w4
    .endr
    orr     w0, w0, w1, lsl #8
    ret
    .size   bin2bcd_uint8, .-bin2bcd_uint8

// Divide twice by 100. In the remainder range 0–99, multiplying by
// 205 and shifting by eleven gives exact tens. Adding six per ten
// advances the radix to sixteen and packs the pair in one byte.
    .global bin2bcd_uint16
    .type   bin2bcd_uint16, %function
bin2bcd_uint16:
    uxth    w1, w0
    mov     w2, #0x851f
    movk    w2, #0x51eb, lsl #16
    mov     w3, #100
    mov     w6, #205
    mov     w7, #6
    mov     w0, #0
    .irp    pos, 0, 8
    umull   x4, w1, w2
    lsr     x4, x4, #37
    msub    w5, w4, w3, w1
    mul     w1, w5, w6
    lsr     w1, w1, #11
    madd    w5, w1, w7, w5
    orr     w0, w0, w5, lsl #\pos
    mov     w1, w4
    .endr
    orr     w0, w0, w1, lsl #16
    ret
    .size   bin2bcd_uint16, .-bin2bcd_uint16

// Feed successive remainders into the top of an 80-bit shift register.
    .global bin2bcd_uint64
    .type   bin2bcd_uint64, %function
bin2bcd_uint64:
    mov     x2, x0
    mov     x0, #0
    mov     x1, #0
    mov     x3, #0xcccccccccccccccc
    add     x3, x3, #1
    mov     x4, #10
    mov     w5, #20
.Lextract:
    umulh   x6, x2, x3
    lsr     x6, x6, #3
    msub    x7, x6, x4, x2
    extr    x0, x1, x0, #4
    lsr     x1, x1, #4
    orr     x1, x1, x7, lsl #12
    mov     x2, x6
    subs    w5, w5, #1
    b.ne    .Lextract
    ret
    .size   bin2bcd_uint64, .-bin2bcd_uint64

// All three historical entries process a full byte. Test units and
// tens separately before moving the next bit through carry.
    .macro  byte_step
    .irp    pos, 0, 4
    ubfx    w2, w0, #\pos, #4
    cmp     w2, #5
    add     w2, w0, #(3 << \pos)
    csel    w0, w2, w0, hs
    .endr
    adds    w1, w1, w1
    adc     w0, w0, w0
    .endm

    .macro  byte_entry name, unroll, expand
    .global \name
    .type   \name, %function
\name:
    lsl     w1, w0, #24
    mov     w0, #0
    .if     \unroll
    .rept   8
    byte_step
    .endr
    .else
    mov     w3, #8
.Lstep\@:
    byte_step
    subs    w3, w3, #1
    b.ne    .Lstep\@
    .endif
    .if     \expand
    and     w1, w0, #0xf0
    and     w2, w0, #0xf00
    and     w0, w0, #15
    orr     w0, w0, w1, lsl #4
    orr     w0, w0, w2, lsl #8
    .endif
    ret
    .size   \name, .-\name
    .endm
    byte_entry bin2bcd_uint4.packed, 0, 0
    byte_entry bin2bcd_uint8.unpacked, 0, 1
    byte_entry bin2bcd_uint8_packed, 1, 0

    .section .note.GNU-stack,"",%progbits
