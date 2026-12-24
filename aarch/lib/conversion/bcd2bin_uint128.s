// =============================================================================
// Project:      asm-linux-maintenance
// File:         bcd2bin_uint128.s
// Description:  Combine two 16-digit decimal groups into one 128-bit integer.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// x1:x0 valid packed BCD to x1:x0 unsigned integer. Scalar alternate
// calls the 64-bit decoder twice. Clobbers volatile state.
    .global bcd2bin_uint128_scalar
    .type   bcd2bin_uint128_scalar, %function
bcd2bin_uint128_scalar:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    str     x1, [sp, #16]
    bl      bcd2bin_uint64
    ldr     x1, [sp, #16]
    str     x0, [sp, #16]
    mov     x0, x1
    bl      bcd2bin_uint64
    mov     x3, x0
    ldr     x2, [sp, #16]
    ldp     x29, x30, [sp], #32
    b       .Ljoin
    .size   bcd2bin_uint128_scalar, .-bcd2bin_uint128_scalar

// Same input and result, requires ASIMD. Clobbers x2–x6, v0–v3 and NZCV.
// Convert sixteen pairs in parallel before reducing two base-100 groups.
    .global bcd2bin_uint128
    .type   bcd2bin_uint128, %function
bcd2bin_uint128:
    fmov    d0, x0
    ins     v0.d[1], x1
    movi    v1.16b, #15
    and     v1.16b, v0.16b, v1.16b
    ushr    v2.16b, v0.16b, #4
    movi    v3.16b, #10
    mla     v1.16b, v2.16b, v3.16b
    mov     x2, #0
    mov     x3, #0
    mov     x4, #100
    .irp    i, 7, 6, 5, 4, 3, 2, 1, 0
    umov    w5, v1.b[\i]
    umov    w6, v1.b[\i+8]
    madd    x2, x2, x4, x5
    madd    x3, x3, x4, x6
    .endr
.Ljoin:
    ldr     x4, =10000000000000000
    mul     x0, x3, x4
    umulh   x1, x3, x4
    adds    x0, x0, x2
    adc     x1, x1, xzr
    ret
    .size   bcd2bin_uint128, .-bcd2bin_uint128

    .section .note.GNU-stack,"",%progbits
