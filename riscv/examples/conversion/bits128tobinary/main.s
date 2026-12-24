# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Shift both halves of an unsigned 128-bit value through carry
#               to show every bit, including leading zeros.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    DIGITS, 128
    .section .rodata
heading:
    .ascii  "conversion to binary of 0x0123456789ABCDEF0123456789ABCDEF...\n"
heading_end:
    .include "../preserve.inc"

    .section .text
    .p2align 2

# Bits128ToBinary writes 128 ASCII digits without a terminator at a0.
# Supply low half a1 and high half a2. The caller owns the byte buffer.
# Preserve all general registers. No error return.
    .global Bits128ToBinary
    .type   Bits128ToBinary, @function
Bits128ToBinary:
    .cfi_startproc
    preserve
    li      a3, DIGITS
.Lbit:
    srli    a4, a2, 63              # Save the outgoing high bit.
    srli    a5, a1, 63
    slli    a2, a2, 1
    or      a2, a2, a5
    slli    a1, a1, 1
    addi    a4, a4, '0'
    sb      a4, 0(a0)
    addi    a0, a0, 1
    addi    a3, a3, -1
    bnez    a3, .Lbit
    restore
    ret
    .cfi_endproc
    .size   Bits128ToBinary, .-Bits128ToBinary
    .global format_u128
    .hidden format_u128
    .set    format_u128, Bits128ToBinary
    .include "../show_u128.inc"
