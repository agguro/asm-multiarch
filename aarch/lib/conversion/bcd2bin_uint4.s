// =============================================================================
// Project:      asm-linux-maintenance
// File:         bcd2bin_uint4.s
// Author:       Aguas Guerreiro Roberto (agguro)
// Description:  Convert 4 bits of valid packed decimal to unsigned binary.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Read the low 4 bits of x0, returning the unsigned integer in x0.
// No other clobbers.
    .global bcd2bin_uint4
    .type   bcd2bin_uint4, %function
bcd2bin_uint4:
    and     w0, w0, #15
    ret
    .size   bcd2bin_uint4, .-bcd2bin_uint4

    .section .note.GNU-stack,"",%progbits
