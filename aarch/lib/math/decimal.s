// =============================================================================
// Project:      asm-linux-maintenance
// File:         decimal.s
// Description:  Agguro's variable-width division by ten for timed math examples.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// decimal128 takes unsigned x1:x0 and x2 just past 39 writable bytes.
// Return the first digit in x0 and byte count in x1. No NUL. Clobber
// x0-x9 and flags. Reserve four zero-extended base-2^32 limbs.
    .global decimal128
    .type   decimal128, %function
decimal128:
    .cfi_startproc
    mov     w3, w0
    lsr     x4, x0, #32
    stp     x3, x4, [sp, #-32]!
    .cfi_def_cfa_offset 32
    mov     w3, w1
    lsr     x4, x1, #32
    stp     x3, x4, [sp, #16]
    mov     x0, x2
    mov     x3, #10
.Ldigit:
    mov     x4, #3
.Lskip:
    ldr     x5, [sp, x4, lsl #3]
    cbnz    x5, .Ldivide
    subs    x4, x4, #1
    b.pl    .Lskip
    cmp     x0, x2
    b.ne    .Ldone
    mov     w5, #'0'                // Input itself was zero
    strb    w5, [x0, #-1]!
    b       .Ldone
.Ldivide:
    mov     x6, xzr
.Llimb:
    ldr     x5, [sp, x4, lsl #3]
    orr     x7, x5, x6, lsl #32     // Bring down a limb below the remainder
    udiv    x8, x7, x3
    msub    x6, x8, x3, x7
    str     x8, [sp, x4, lsl #3]
    subs    x4, x4, #1
    b.pl    .Llimb
    add     w6, w6, #'0'
    strb    w6, [x0, #-1]!
    b       .Ldigit
.Ldone:
    sub     x1, x2, x0
    add     sp, sp, #32
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   decimal128, .-decimal128

    .section .note.GNU-stack,"",%progbits
