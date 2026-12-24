// =============================================================================
// Project:      asm-linux-maintenance
// File:         bcd2bin_uint64.s
// Author:       Aguas Guerreiro Roberto (agguro)
// Description:  Convert 64 bits of valid packed decimal to unsigned binary.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Read the low 64 bits of x0, returning the unsigned integer in x0.
// Clobbers x2–x5. No validation or memory writes.
    .global bcd2bin_uint64
    .type   bcd2bin_uint64, %function
bcd2bin_uint64:
    mov     x2, x0
    .set    FIRST_GROUP, 1
    // Bring successive high nibbles to the bottom. Two shifted additions
    // implement accumulator times ten plus digit, without a multiply.
    .rept   2
    mov     w0, #0
    .rept   8
    ror     x2, x2, #60
    and     w3, w2, #15
    add     w0, w0, w0, lsl #2
    add     w0, w3, w0, lsl #1
    .endr
    // Retain the first group while the second reuses w0.
    .if     FIRST_GROUP
    mov     w4, w0
    .set    FIRST_GROUP, 0
    .endif
    .endr
    ldr     w5, =100000000
    madd    x0, x4, x5, x0
    ret
    .size   bcd2bin_uint64, .-bcd2bin_uint64

    .section .note.GNU-stack,"",%progbits
