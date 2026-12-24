# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Format an unsigned 128-bit value in hexadecimal.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    DIGITS, 32
    .section .rodata
heading:
    .ascii  "conversion to hexadecimal of "
    .rept   2
    .ascii  "0000000100100011010001010110011110001001101010111100110111101111"
    .endr
    .byte   10
heading_end:
    .include "../preserve.inc"

    .section .text
    .p2align 2

# Bits128ToHexadecimal writes 32 ASCII digits without a terminator at a0.
# Supply low half a1 and high half a2. The caller owns the byte buffer.
# Preserve all general registers. No error return.
    .global Bits128ToHexadecimal
    .type   Bits128ToHexadecimal, @function
Bits128ToHexadecimal:
    .cfi_startproc
    preserve
    li      a3, DIGITS
    li      a5, 4
.Ldigit:
    li      a4, 0
.Lbit:
    srli    a6, a2, 63              # Collect high bits in display order.
    slli    a4, a4, 1
    or      a4, a4, a6
    srli    a6, a1, 63
    slli    a2, a2, 1
    or      a2, a2, a6
    slli    a1, a1, 1
    addi    a5, a5, -1
    bnez    a5, .Lbit
    li      a6, 10
    bltu    a4, a6, .Lemit
    addi    a4, a4, 7               # Skip punctuation before uppercase A.
.Lemit:
    addi    a4, a4, '0'
    sb      a4, 0(a0)
    addi    a0, a0, 1
    li      a5, 4
    addi    a3, a3, -1
    bnez    a3, .Ldigit
    restore
    ret
    .cfi_endproc
    .size   Bits128ToHexadecimal, .-Bits128ToHexadecimal
    .global format_u128
    .hidden format_u128
    .set    format_u128, Bits128ToHexadecimal
    .include "../show_u128.inc"
