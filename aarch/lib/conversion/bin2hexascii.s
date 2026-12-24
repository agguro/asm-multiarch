// =============================================================================
// Project:      asm-linux-maintenance
// File:         bin2hexascii.s
// Author:       Aguas Guerreiro Roberto (agguro)
// Description:  Convert scalar fields to uppercase ASCII in store order.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Pass low input bits in x0. Store x0 then x1 for sixteen digits.
// Smaller results use only x0. Clobbers x1–x3 and NZCV.
    .global bin2hexascii_uint4
    .type   bin2hexascii_uint4, %function
bin2hexascii_uint4:
    and     w0, w0, #15
    cmp     w0, #10
    cset    w1, hs
    mov     w2, #7
    add     w0, w0, #'0'
    madd    w0, w1, w2, w0
    ret
    .size   bin2hexascii_uint4, .-bin2hexascii_uint4

// Expand four or eight digits, isolating each group before the next
// shift. A carry into bit four selects a correction of seven.
    .macro  convert reg, wide
    .if     \wide
    orr     \reg, \reg, \reg, lsl #16
    and     \reg, \reg, #0x0000ffff0000ffff
    .endif
    orr     \reg, \reg, \reg, lsl #8
    and     \reg, \reg, #0x00ff00ff00ff00ff
    orr     \reg, \reg, \reg, lsl #4
    and     \reg, \reg, #0x0f0f0f0f0f0f0f0f
    mov     x2, #0x0606060606060606
    add     x2, x2, \reg
    and     x2, x2, #0x1010101010101010
    lsr     x2, x2, #4
    mov     x3, #7
    madd    \reg, x2, x3, \reg
    mov     x3, #0x3030303030303030
    add     \reg, \reg, x3
    rev     \reg, \reg
    .endm
    .global bin2hexascii_uint16
    .type   bin2hexascii_uint16, %function
bin2hexascii_uint16:
    uxth    w0, w0
    convert x0, 0
    lsr     x0, x0, #32             // Discard the four padding digits
    ret
    .size   bin2hexascii_uint16, .-bin2hexascii_uint16

    .global bin2hexascii_uint32
    .type   bin2hexascii_uint32, %function
bin2hexascii_uint32:
    mov     w0, w0
    convert x0, 1
    ret
    .size   bin2hexascii_uint32, .-bin2hexascii_uint32

    .global bin2hexascii_uint64
    .type   bin2hexascii_uint64, %function
bin2hexascii_uint64:
    mov     w1, w0
    lsr     x0, x0, #32
    convert x0, 1
    convert x1, 1
    ret
    .size   bin2hexascii_uint64, .-bin2hexascii_uint64

    .section .note.GNU-stack,"",%progbits
