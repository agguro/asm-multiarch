# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2bcdP.s
# Author:       Aguas Guerreiro Roberto (agguro), original byte and dword paths
# Description:  Convert unsigned integers to packed decimal in registers.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# All entries take the low source bits in a0. Units occupy the low
# nibble of a0. Only uint64 returns additional digits in a1.
# Leaf routines may change a0–a6.
    .global bin2bcdP_uint4
    .type   bin2bcdP_uint4, @function
bin2bcdP_uint4:
    andi    a0, a0, 15
    addi    a1, a0, 6               # Skip the six unused digit codes
    sltiu   a2, a0, 10
    bnez    a2, 1f
    mv      a0, a1
1:
    ret
    .size   bin2bcdP_uint4, .-bin2bcdP_uint4

# The leading digit stays below five until the last shift. Correct
# each lower digit separately before appending the next input bit.
    .macro  small bits, digits
    .global bin2bcdP_uint\bits
    .type   bin2bcdP_uint\bits, @function
bin2bcdP_uint\bits:
    slli    a1, a0, (64-\bits)
    li      a0, 0
    .rept   \bits
    .set    .Lpos, 0
    .rept   \digits
    srli    a2, a0, .Lpos
    andi    a2, a2, 15
    sltiu   a2, a2, 5
    addi    a2, a2, -1
    andi    a2, a2, 3
    slli    a2, a2, .Lpos
    add     a0, a0, a2
    .set    .Lpos, .Lpos+4
    .endr
    srli    a2, a1, 63
    slli    a1, a1, 1
    slli    a0, a0, 1
    or      a0, a0, a2
    .endr
    ret
    .size   bin2bcdP_uint\bits, .-bin2bcdP_uint\bits
    .endm
    small   8, 2
    small   16, 4

# Visit nine digits by rotation. Restore their positions before
# transferring the high source bit into bit zero.
    .global bin2bcdP_dword
    .type   bin2bcdP_dword, @function
bin2bcdP_dword:
    slli    a1, a0, 32
    li      a0, 0
    .rept   32
    .rept   9
    andi    a2, a0, 15
    sltiu   a2, a2, 5
    addi    a2, a2, -1
    andi    a2, a2, 3
    add     a0, a0, a2
    slli    a2, a0, 60
    srli    a0, a0, 4
    or      a0, a0, a2
    .endr
    slli    a2, a0, 36
    srli    a0, a0, 28
    or      a0, a0, a2
    srli    a2, a1, 63
    slli    a1, a1, 1
    slli    a0, a0, 1
    or      a0, a0, a2
    .endr
    ret
    .size   bin2bcdP_dword, .-bin2bcdP_dword

# Adding three sets bit three exactly for digits 5–9. Scale those
# isolated bits back down to a correction of three per affected digit.
    .global bin2bcdP_uint64
    .type   bin2bcdP_uint64, @function
bin2bcdP_uint64:
    mv      a2, a0
    li      a0, 0
    li      a1, 0
    li      a3, 64
    li      a4, 0x3333333333333333
    li      a6, 0x8888888888888888
.Lbit:
    .irp    limb, a0, a1
    add     a5, \limb, a4
    and     a5, a5, a6
    srli    a5, a5, 2
    add     \limb, \limb, a5
    srli    a5, a5, 1
    add     \limb, \limb, a5
    .endr
    srli    a5, a0, 63
    slli    a1, a1, 1
    or      a1, a1, a5
    srli    a5, a2, 63
    slli    a0, a0, 1
    or      a0, a0, a5
    slli    a2, a2, 1
    addi    a3, a3, -1
    bne     a3, zero, .Lbit
    ret
    .size   bin2bcdP_uint64, .-bin2bcdP_uint64

    .section .note.GNU-stack,"",@progbits
