// =============================================================================
// Project:      asm-linux-maintenance
// File:         fraction.inc
// Description:  Fraction objects with relative method offsets and binary GCD.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    numerator, 0
    .equ    denominator, 8
    .equ    sign, 16
    .equ    load_method, 20
    .equ    simplify_method, 24
    .equ    write_method, 28
    .equ    stride, 32

    .section .data
    .balign 8
coefficients:
    .rept   3
    .quad   0, 0
    .long   1
    .long   fraction_load-.
    .long   fraction_simplify-.
    .long   fraction_write-.
    .endr

    .section .text

    .p2align 2
// Resolve the signed offset relative to its own field. x0 is the object.
    .macro  invoke method
    add     x9, x0, #\method
    ldrsw   x10, [x9]
    add     x9, x9, x10
    blr     x9
    .endm

// fraction_load takes object x0 and signed ratio x1/x2. Save unsigned
// magnitudes and sign. Preserve x0. Reject zero denominators.
    .type   fraction_load, %function
fraction_load:
    cbz     x2, .Lbad
    eor     x3, x1, x2
    asr     x3, x3, #63
    orr     w3, w3, #1
    cmp     x1, #0
    cneg    x1, x1, mi              // Magnitude 2^63 is valid
    cmp     x2, #0
    cneg    x2, x2, mi
    stp     x1, x2, [x0]
    str     w3, [x0, #sign]
    ret
    .size   fraction_load, .-fraction_load

// Reduce the object at x0 with Stein's binary GCD. Clobber x1-x6 and flags.
    .type   fraction_simplify, %function
fraction_simplify:
    ldp     x1, x2, [x0]
    cbnz    x1, .Lcommon
    mov     x2, #1
    str     x2, [x0, #denominator]
    ret
.Lcommon:
    mov     x3, xzr
.Lboth:
    orr     x4, x1, x2
    tbnz    x4, #0, .Lodd_u
    lsr     x1, x1, #1
    lsr     x2, x2, #1
    add     x3, x3, #1
    b       .Lboth
.Lodd_u:
    tbnz    x1, #0, .Lodd_v
    lsr     x1, x1, #1
    b       .Lodd_u
.Lodd_v:
    tbnz    x2, #0, .Lorder
    lsr     x2, x2, #1
    b       .Lodd_v
.Lorder:
    cmp     x1, x2
    b.ls    .Lsubtract
    eor     x2, x1, x2
    eor     x1, x1, x2
    eor     x2, x1, x2
.Lsubtract:
    subs    x2, x2, x1
    b.ne    .Lodd_v
    lsl     x4, x1, x3              // Restore common powers of two
    ldp     x5, x6, [x0]
    udiv    x5, x5, x4
    udiv    x6, x6, x4
    stp     x5, x6, [x0]
    ret
    .size   fraction_simplify, .-fraction_simplify

// Private decimal writer. Append unsigned x0 at x1, advancing x1.
// Allow 20 bytes. Clobber x0-x5 and flags. Reserve aligned scratch.
    .type   decimal, %function
decimal:
    mov     x2, sp
    sub     sp, sp, #32
    mov     x3, #10
.Ldivide:
    udiv    x4, x0, x3
    msub    x5, x4, x3, x0
    add     w5, w5, #'0'
    strb    w5, [x2, #-1]!
    mov     x0, x4
    cbnz    x0, .Ldivide
    add     x3, sp, #32
.Lcopy:
    ldrb    w0, [x2], #1
    strb    w0, [x1], #1
    cmp     x2, x3
    b.lo    .Lcopy
    add     sp, sp, #32
    ret
    .size   decimal, .-decimal

// fraction_write takes object x0, cursor x1 and degree w2 (2,1,0)
// or standalone mode -1 or -2 (force plus). Return advanced cursor x0.
// Allow 45 bytes. May change volatile registers and flags.
    .type   fraction_write, %function
fraction_write:
    stp     x19, x30, [sp, #-32]!
    str     x20, [sp, #16]
    mov     x19, x0
    mov     w20, w2
    ldr     x0, [x19]
    cbnz    x0, .Lsign
    tbz     w20, #31, .Lfinish
.Lsign:
    ldr     w2, [x19, #sign]
    mov     w3, #'-'
    tbnz    w2, #31, .Lemit
    cmp     w20, #2
    b.eq    .Lnum
    cmn     w20, #1
    b.eq    .Lnum
    mov     w3, #'+'
.Lemit:
    strb    w3, [x1], #1
.Lnum:
    cmp     x0, #1
    b.ne    .Lshow
    cmp     w20, #0
    b.gt    .Lvariable
.Lshow:
    bl      decimal
    cmp     w20, #0
    b.le    .Lslash
.Lvariable:
    mov     w3, #'x'
    strb    w3, [x1], #1
    cmp     w20, #2
    b.ne    .Lslash
    mov     w3, #0xb2c2             // UTF-8 superscript two
    strh    w3, [x1], #2
.Lslash:
    ldr     x0, [x19, #denominator]
    tbnz    w20, #31, .Lshow_den
    cmp     x0, #1
    b.eq    .Lfinish
.Lshow_den:
    mov     w3, #'/'
    strb    w3, [x1], #1
    bl      decimal
.Lfinish:
    mov     x0, x1
    ldr     x20, [sp, #16]
    ldp     x19, x30, [sp], #32
    ret
    .size   fraction_write, .-fraction_write
