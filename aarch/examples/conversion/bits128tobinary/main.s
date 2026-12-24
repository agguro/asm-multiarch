// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Shift both halves of an unsigned 128-bit value through carry
//               to show every bit, including leading zeros.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    DIGITS, 128
    .section .rodata
heading:
    .ascii  "conversion to binary of 0x0123456789ABCDEF0123456789ABCDEF...\n"
    .equ    heading_size, .-heading

    .section .text
    .p2align 2

// Bits128ToBinary writes 128 ASCII digits without a terminator at x0.
// Supply low half x1 and high half x2. The caller owns the byte buffer.
// Preserve all general registers and NZCV. No error return.
    .global Bits128ToBinary
    .type   Bits128ToBinary, %function
Bits128ToBinary:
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
.Lbit:
    adds    x1, x1, x1              // Low bit 63 carries into the high word
    adcs    x2, x2, x2
    adc     w4, wzr, wzr            // Outgoing bit becomes the next digit
    add     w4, w4, #'0'
    strb    w4, [x0], #1
    subs    w3, w3, #1
    b.ne    .Lbit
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
    .size   Bits128ToBinary, .-Bits128ToBinary
    .global format_u128
    .hidden format_u128
    .set    format_u128, Bits128ToBinary
    .include "../show_u128.inc"
