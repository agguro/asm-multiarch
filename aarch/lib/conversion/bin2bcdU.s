// =============================================================================
// Project:      asm-linux-maintenance
// File:         bin2bcdU.s
// Author:       Aguas Guerreiro Roberto (agguro), original byte and dword paths
// Description:  Expand packed decimal nibbles to digit bytes, units first.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Insert each low nibble at a byte boundary. Leave remaining digits
// in x2 for the ten-digit case. All calls allow AAPCS64 volatile state.
    .macro  unpack count
    mov     x2, x0
    mov     x0, #0
    .set    .Lpos, 0
    .rept   \count
    bfi     x0, x2, #.Lpos, #4
    lsr     x2, x2, #4
    .set    .Lpos, .Lpos+8
    .endr
    .endm

// Input occupies the low bits of x0. Return zero-padded bytes in x0.
    .macro  small bits, count
    .global bin2bcdU_uint\bits
    .type   bin2bcdU_uint\bits, %function
bin2bcdU_uint\bits:
    str     x30, [sp, #-16]!
    bl      bin2bcdP_uint\bits
    ldr     x30, [sp], #16
    unpack  \count
    ret
    .size   bin2bcdU_uint\bits, .-bin2bcdU_uint\bits
    .endm
    small   4, 2
    small   8, 3
    .global bin2bcd_uint8_unpacked
    .type   bin2bcd_uint8_unpacked, %function
    .set    bin2bcd_uint8_unpacked, bin2bcdU_uint8
    small   16, 5

// x0 addresses ten writable bytes and x1 four little-endian bytes.
// Save the destination above the single packed scratch limb. Return
// the same ten digit bytes in x1:x0, with unused bits cleared.
    .global bin2bcdU_uint32
    .type   bin2bcdU_uint32, %function
bin2bcdU_uint32:
    sub     sp, sp, #32
    stp     x0, x30, [sp, #16]
    mov     x0, #4
    mov     x2, sp
    bl      bin2bcdP_big
    ldp     x3, x30, [sp, #16]
    add     sp, sp, #32
    unpack  8
    and     w1, w2, #15
    lsr     w2, w2, #4
    bfi     w1, w2, #8, #4
    str     x0, [x3]
    strh    w1, [x3, #8]
    ret
    .size   bin2bcdU_uint32, .-bin2bcdU_uint32

// Convert x0 into twenty bytes at x1. The high limb supplies the
// last four bytes. No terminator or register result.
    .global bin2bcdU_uint64
    .type   bin2bcdU_uint64, %function
bin2bcdU_uint64:
    stp     x1, x30, [sp, #-16]!
    bl      bin2bcdP_uint64
    ldp     x3, x30, [sp], #16
    .set    .Loffset, 0
    .rept   20
    .if     .Loffset == 16
    mov     x0, x1
    .endif
    and     w2, w0, #15
    strb    w2, [x3, #.Loffset]
    lsr     x0, x0, #4
    .set    .Loffset, .Loffset+1
    .endr
    ret
    .size   bin2bcdU_uint64, .-bin2bcdU_uint64

    .section .note.GNU-stack,"",%progbits
