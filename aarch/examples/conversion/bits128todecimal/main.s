// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Format an unsigned 128-bit value in decimal.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    DIGITS, 39
    .section .rodata
heading:
    .ascii  "conversion to decimal of 0x0123456789ABCDEF0123456789ABCDEF...\n"
    .equ    heading_size, .-heading

    .section .text
    .p2align 2

// Bits128ToDecimal writes 39 ASCII digits without a terminator at x0.
// Supply low half x1 and high half x2. The caller owns the byte buffer.
// Preserve all general registers and NZCV. No error return.
    .global Bits128ToDecimal
    .type   Bits128ToDecimal, %function
Bits128ToDecimal:
    .cfi_startproc
    stp     x0, x1, [sp, #-112]!
    .cfi_def_cfa_offset 112
    stp     x2, x3, [sp, #16]
    stp     x4, x5, [sp, #32]
    stp     x6, x7, [sp, #48]
    stp     x8, x9, [sp, #64]
    stp     x10, x11, [sp, #80]
    mrs     x3, nzcv
    stp     x12, x3, [sp, #96]
    mov     w3, #DIGITS
    // Extract the upper limb of each half through carry, 32 bits each.
    mov     x4, xzr
    mov     x6, xzr
    mov     w8, #32
.Lsplit:
    adds    x1, x1, x1
    adc     x4, x4, x4
    adds    x2, x2, x2
    adc     x6, x6, x6
    subs    w8, w8, #1
    b.ne    .Lsplit
    lsr     x5, x1, #32
    lsr     x7, x2, #32
    add     x0, x0, #DIGITS
    mov     x8, #10
.Ldigit:
    // Divide x6:x7:x4:x5 in base 2^32. Each partial dividend has a
    // high word of at most nine, so signed division stays positive.
    mov     x9, xzr
    .irp    limb, x6, x7, x4, x5
    orr     x10, \limb, x9, lsl #32
    sdiv    \limb, x10, x8
    msub    x9, \limb, x8, x10
    .endr
    add     w9, w9, #'0'
    strb    w9, [x0, #-1]!          // Units arrive first
    subs    w3, w3, #1
    b.ne    .Ldigit
    ldp     x12, x3, [sp, #96]
    msr     nzcv, x3
    ldp     x10, x11, [sp, #80]
    ldp     x8, x9, [sp, #64]
    ldp     x6, x7, [sp, #48]
    ldp     x4, x5, [sp, #32]
    ldp     x2, x3, [sp, #16]
    ldp     x0, x1, [sp], #112
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   Bits128ToDecimal, .-Bits128ToDecimal
    .global format_u128
    .hidden format_u128
    .set    format_u128, Bits128ToDecimal
    .include "../show_u128.inc"
