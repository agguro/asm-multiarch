// =============================================================================
// Project:      asm-linux-maintenance
// File:         u64toa.s
// Description:  Format decimal digits backwards using reciprocal multiplication.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2

// u64toa takes unsigned x0, writable buffer x1 and capacity x2.
// Return x0 = 0, x1 = first digit and x2 = length without a terminator.
// On overflow return 1, leaving any low digits at the end of the buffer.
// Clobbers x0-x8 and NZCV. Leaf with no stack or alignment requirements.
    .global u64toa
    .type   u64toa, %function
u64toa:
    .cfi_startproc
    add     x3, x1, x2
    mov     x4, x3
    mov     x5, #0xcccccccccccccccc
    movk    x5, #0xcccd             // Ceiling of 2^67 / 10
    mov     x6, #10
.Ldigit:
    cmp     x4, x1
    b.eq    .Lshort
    umulh   x7, x0, x5
    lsr     x7, x7, #3              // Exact quotient for all unsigned inputs
    msub    x8, x7, x6, x0
    add     w8, w8, #'0'
    strb    w8, [x4, #-1]!
    mov     x0, x7
    cbnz    x0, .Ldigit
    mov     x1, x4
    sub     x2, x3, x4
    ret
.Lshort:
    mov     x0, #1
    ret
    .cfi_endproc
    .size   u64toa, .-u64toa

    .section .note.GNU-stack,"",%progbits
