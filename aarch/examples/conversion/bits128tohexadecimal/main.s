// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Format an unsigned 128-bit value in hexadecimal.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    DIGITS, 32
    .section .rodata
heading:
    .ascii  "conversion to hexadecimal of "
    .rept   2
    .ascii  "0000000100100011010001010110011110001001101010111100110111101111"
    .endr
    .byte   10
    .equ    heading_size, .-heading

    .section .text
    .p2align 2

// Bits128ToHexadecimal writes 32 ASCII digits without a terminator at x0.
// Supply low half x1 and high half x2. The caller owns the byte buffer.
// Preserve all general registers and NZCV. No error return.
    .global Bits128ToHexadecimal
    .type   Bits128ToHexadecimal, %function
Bits128ToHexadecimal:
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
.Ldigit:
    mov     w4, wzr
    mov     w5, #4
.Lbit:
    adds    x1, x1, x1
    adcs    x2, x2, x2
    adc     w4, w4, w4              // Collect the outgoing nibble MSB first
    subs    w5, w5, #1
    b.ne    .Lbit
    add     w4, w4, #'0'
    cmp     w4, #'9'
    add     w5, w4, #7              // Skip punctuation before uppercase A
    csel    w4, w5, w4, hi
    strb    w4, [x0], #1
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
    .size   Bits128ToHexadecimal, .-Bits128ToHexadecimal
    .global format_u128
    .hidden format_u128
    .set    format_u128, Bits128ToHexadecimal
    .include "../show_u128.inc"
