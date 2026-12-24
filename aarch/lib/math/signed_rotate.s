// =============================================================================
// Project:      asm-linux-maintenance
// File:         signed_rotate.s
// Description:  Rotate a field below its sign bit while preserving higher bits.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// srol and sror take x0 value, x1 signed field width and x2 unsigned
// distance. Return x0 unchanged outside widths 2–64. Clobber x2–x7, NZCV.
    .global srol
    .type   srol, %function
srol:
    mov     w3, #0
    b       .Lrotate
    .size   srol, .-srol

    .global sror
    .type   sror, %function
sror:
    mov     w3, #1
    b       .Lrotate
    .size   sror, .-sror

// w3 selects right rotation. Reduce the distance modulo width minus one
// so large counts stay bounded and both nonzero shifts remain below 64.
    .type   .Lrotate, %function
.Lrotate:
    sub     x4, x1, #2
    cmp     x4, #62
    b.hi    .Ldone
    sub     x4, x1, #1
    udiv    x5, x2, x4
    msub    x2, x5, x4, x2
    cbz     x2, .Ldone
    mov     x5, #-1
    lsl     x5, x5, x4              // Mask for sign and all higher bits
    bic     x6, x0, x5
    and     x0, x0, x5
    sub     x7, x4, x2
    cmp     w3, #0
    csel    x3, x2, x7, eq
    csel    x2, x7, x2, eq
    lsl     x7, x6, x3
    bic     x7, x7, x5
    lsr     x6, x6, x2
    orr     x0, x0, x7
    orr     x0, x0, x6
.Ldone:
    ret
    .size   .Lrotate, .-.Lrotate

    .section .note.GNU-stack,"",%progbits
