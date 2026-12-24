// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Format an unsigned 128-bit value in octal.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    DIGITS, 43
    .section .rodata
heading:
    .ascii  "conversion to octal of 0x0123456789ABCDEF0123456789ABCDEF...\n"
    .equ    heading_size, .-heading

    .section .text
    .p2align 2

// Bits128ToOctal writes 43 ASCII digits without a terminator at x0.
// Supply low half x1 and high half x2. The caller owns the byte buffer.
// Preserve all general registers and NZCV. No error return.
    .global Bits128ToOctal
    .type   Bits128ToOctal, %function
Bits128ToOctal:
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
    cmp     w3, #DIGITS
    b.eq    .Lpair                  // 128 bits = 2 + 42 groups of 3
    adds    x1, x1, x1
    adcs    x2, x2, x2
    adc     w4, w4, w4
.Lpair:
    .rept   2
    adds    x1, x1, x1
    adcs    x2, x2, x2
    adc     w4, w4, w4
    .endr
    add     w4, w4, #'0'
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
    .size   Bits128ToOctal, .-Bits128ToOctal
    .global format_u128
    .hidden format_u128
    .set    format_u128, Bits128ToOctal
    .include "../show_u128.inc"
