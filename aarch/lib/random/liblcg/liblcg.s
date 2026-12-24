// =============================================================================
// Project:      asm-linux-maintenance
// File:         liblcg.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Congruential recurrence returning the high state word.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../seed.inc"

// No arguments. Update all 64 bits, then return the high 32 in w0.
// Clobbers x1–x4. Access to the single stream must be serialized.
    .global get_random_number
    .type   get_random_number, %function
get_random_number:
    adr     x1, seed
    ldr     x0, [x1]
    ldr     x2, =69069
    ldr     x3, =362437
    .ifdef  full_product
    umulh   x4, x0, x2              // Retain the full product lesson
    mul     x0, x0, x2
    add     x0, x0, x3
    .else
    madd    x0, x0, x2, x3
    .endif
    str     x0, [x1]
    lsr     x0, x0, #32
    ret
    .size   get_random_number, .-get_random_number

    .section .note.GNU-stack,"",%progbits
