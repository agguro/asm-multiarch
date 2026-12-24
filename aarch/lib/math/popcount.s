// =============================================================================
// Project:      asm-linux-maintenance
// File:         popcount.s
// Description:  Count selected bits in parallel using integer registers.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// x0 value, x1 zero selects clear bits and any other value selects ones.
// Return 0–64 in x0. Clobbers x2 and NZCV. No SIMD requirement.
    .global popcount
    .type   popcount, %function
popcount:
    cmp     x1, #0
    cinv    x0, x0, eq
    lsr     x2, x0, #1
    and     x2, x2, #0x5555555555555555
    sub     x0, x0, x2              // Each two-bit group now holds its count
    lsr     x2, x0, #2
    and     x2, x2, #0x3333333333333333
    and     x0, x0, #0x3333333333333333
    add     x0, x0, x2
    add     x0, x0, x0, lsr #4
    and     x0, x0, #0x0f0f0f0f0f0f0f0f
    mov     x2, #0x0101010101010101
    mul     x0, x0, x2              // Top byte accumulates all byte counts
    lsr     x0, x0, #56
    ret
    .size   popcount, .-popcount

    .section .note.GNU-stack,"",%progbits
