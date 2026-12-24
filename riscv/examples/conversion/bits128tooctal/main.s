# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Format an unsigned 128-bit value in octal.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    DIGITS, 43
    .section .rodata
heading:
    .ascii  "conversion to octal of 0x0123456789ABCDEF0123456789ABCDEF...\n"
heading_end:
    .include "../preserve.inc"

    .section .text
    .p2align 2

# Bits128ToOctal writes 43 ASCII digits without a terminator at a0.
# Supply low half a1 and high half a2. The caller owns the byte buffer.
# Preserve all general registers. No error return.
    .global Bits128ToOctal
    .type   Bits128ToOctal, @function
Bits128ToOctal:
    .cfi_startproc
    preserve
    li      a3, DIGITS
    li      a5, 2                   # First pair, then 42 groups of three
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
    addi    a4, a4, '0'
    sb      a4, 0(a0)
    addi    a0, a0, 1
    li      a5, 3
    addi    a3, a3, -1
    bnez    a3, .Ldigit
    restore
    ret
    .cfi_endproc
    .size   Bits128ToOctal, .-Bits128ToOctal
    .global format_u128
    .hidden format_u128
    .set    format_u128, Bits128ToOctal
    .include "../show_u128.inc"
