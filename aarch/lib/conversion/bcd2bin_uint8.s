// =============================================================================
// Project:      asm-linux-maintenance
// File:         bcd2bin_uint8.s
// Author:       Aguas Guerreiro Roberto (agguro)
// Description:  Convert 8 bits of valid packed decimal to unsigned binary.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Read the low 8 bits of x0, returning the unsigned integer in x0.
// Clobbers x2–x5. No validation or memory writes.
    .global bcd2bin_uint8
    .type   bcd2bin_uint8, %function
bcd2bin_uint8:
    ubfx    w2, w0, #4, #4
    and     w0, w0, #15
    add     w2, w2, w2, lsl #2      // Five tens, doubled below
    add     w0, w0, w2, lsl #1
    ret
    .size   bcd2bin_uint8, .-bcd2bin_uint8

    .section .note.GNU-stack,"",%progbits
