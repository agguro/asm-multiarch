// =============================================================================
// Project:      asm-linux-maintenance
// File:         bcd2bin_uint16.s
// Author:       Aguas Guerreiro Roberto (agguro)
// Description:  Convert 16 bits of valid packed decimal to unsigned binary.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Read the low 16 bits of x0, returning the unsigned integer in x0.
// Clobbers x2–x5. No validation or memory writes.
    .global bcd2bin_uint16
    .type   bcd2bin_uint16, %function
bcd2bin_uint16:
    lsl     x2, x0, #48
    // Bring successive high nibbles to the bottom. Two shifted additions
    // implement accumulator times ten plus digit, without a multiply.
    .rept   1
    mov     w0, #0
    .rept   4
    ror     x2, x2, #60
    and     w3, w2, #15
    add     w0, w0, w0, lsl #2
    add     w0, w3, w0, lsl #1
    .endr
    .endr
    ret
    .size   bcd2bin_uint16, .-bcd2bin_uint16

    .section .note.GNU-stack,"",%progbits
