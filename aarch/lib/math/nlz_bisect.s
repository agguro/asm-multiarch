// =============================================================================
// Project:      asm-linux-maintenance
// File:         nlz_bisect.s
// Description:  Josephus leading-zero bisection from Hacker's Delight, 2nd ed.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2

// nlz_bisect returns the leading zero count of unsigned x0 in x0 (0..64).
// Leaf using x1-x4 and NZCV. No memory access or error return.
    .global nlz_bisect
    .type   nlz_bisect, %function
nlz_bisect:
    mov     x1, x0
    mov     x0, #64
    cmp     x1, #2
    b.hi    .Lsearch
    sub     x0, x0, x1              // Direct answers for 0, 1 and 2
    ret

.Lsearch:
    mov     x0, xzr
    mov     x2, #32
    mov     x3, #0xffffffff00000000
.Lhalf:
    tst     x1, x3
    lsl     x4, x1, x2
    csel    x1, x4, x1, eq          // Only discard a known zero prefix
    add     x4, x0, x2
    csel    x0, x4, x0, eq
    lsr     x2, x2, #1
    lsl     x3, x3, x2
    cbnz    x2, .Lhalf
    ret
    .size   nlz_bisect, .-nlz_bisect

    .section .note.GNU-stack,"",%progbits
