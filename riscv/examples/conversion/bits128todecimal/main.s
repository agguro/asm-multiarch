# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Format an unsigned 128-bit value in decimal.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    DIGITS, 39
    .section .rodata
heading:
    .ascii  "conversion to decimal of 0x0123456789ABCDEF0123456789ABCDEF...\n"
heading_end:
    .include "../preserve.inc"

    .section .text
    .p2align 2

# Bits128ToDecimal writes 39 ASCII digits without a terminator at a0.
# Supply low half a1 and high half a2. The caller owns the byte buffer.
# Preserve all general registers. No error return.
    .global Bits128ToDecimal
    .type   Bits128ToDecimal, @function
Bits128ToDecimal:
    .cfi_startproc
    preserve
    # Split into four unsigned limbs with the most significant in a3.
    srli    a3, a2, 32
    slli    a4, a2, 32
    srli    a4, a4, 32
    srli    a5, a1, 32
    slli    a6, a1, 32
    srli    a6, a6, 32
    li      a7, DIGITS
    addi    a0, a0, DIGITS
    li      t0, 10
.Ldigit:
    li      t1, 0
    .irp    limb, a3, a4, a5, a6
    slli    t1, t1, 32              # Remainder below ten precedes next limb.
    or      t2, t1, \limb
    divu    \limb, t2, t0
    remu    t1, t2, t0
    .endr
    addi    a0, a0, -1
    addi    t1, t1, '0'
    sb      t1, 0(a0)
    addi    a7, a7, -1
    bnez    a7, .Ldigit
    restore
    ret
    .cfi_endproc
    .size   Bits128ToDecimal, .-Bits128ToDecimal
    .global format_u128
    .hidden format_u128
    .set    format_u128, Bits128ToDecimal
    .include "../show_u128.inc"
