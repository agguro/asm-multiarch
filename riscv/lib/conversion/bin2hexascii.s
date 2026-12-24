# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2hexascii.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Convert scalar fields to uppercase ASCII in store order.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Pass low input bits in a0. Store a0 then a1 for sixteen digits.
# Smaller results use only a0. Clobbers a1–a3 and t0.
    .global bin2hexascii_uint4
    .type   bin2hexascii_uint4, @function
bin2hexascii_uint4:
    andi    a0, a0, 15
    sltiu   a1, a0, 10
    xori    a1, a1, 1
    li      a2, 7
    addi    a0, a0, '0'
    mul     a1, a1, a2
    add     a0, a0, a1
    ret
    .size   bin2hexascii_uint4, .-bin2hexascii_uint4

# Expand four or eight digits, isolating each group before the next
# shift. A carry into bit four selects a correction of seven.
    .macro  convert reg, wide
    .if     \wide
    slli    t0, \reg, 16
    or      \reg, \reg, t0
    li      t0, 0x0000ffff0000ffff
    and     \reg, \reg, t0
    .endif
    slli    t0, \reg, 8
    or      \reg, \reg, t0
    li      t0, 0x00ff00ff00ff00ff
    and     \reg, \reg, t0
    slli    t0, \reg, 4
    or      \reg, \reg, t0
    li      t0, 0x0f0f0f0f0f0f0f0f
    and     \reg, \reg, t0
    li      a2, 0x0606060606060606
    add     a2, a2, \reg
    li      t0, 0x1010101010101010
    and     a2, a2, t0
    srli    a2, a2, 4
    li      a3, 7
    mul     a2, a2, a3
    add     \reg, \reg, a2
    li      a3, 0x3030303030303030
    add     \reg, \reg, a3
    li      t0, 0
    .rept   8
    andi    a2, \reg, 255
    slli    t0, t0, 8
    or      t0, t0, a2
    srli    \reg, \reg, 8
    .endr
    mv      \reg, t0
    .endm
    .global bin2hexascii_uint16
    .type   bin2hexascii_uint16, @function
bin2hexascii_uint16:
    slli    a0, a0, 48
    srli    a0, a0, 48
    convert a0, 0
    srli    a0, a0, 32              # Discard the four padding digits
    ret
    .size   bin2hexascii_uint16, .-bin2hexascii_uint16

    .global bin2hexascii_uint32
    .type   bin2hexascii_uint32, @function
bin2hexascii_uint32:
    slli    a0, a0, 32
    srli    a0, a0, 32
    convert a0, 1
    ret
    .size   bin2hexascii_uint32, .-bin2hexascii_uint32

    .global bin2hexascii_uint64
    .type   bin2hexascii_uint64, @function
bin2hexascii_uint64:
    slli    a1, a0, 32
    srli    a1, a1, 32
    srli    a0, a0, 32
    convert a0, 1
    convert a1, 1
    ret
    .size   bin2hexascii_uint64, .-bin2hexascii_uint64

    .section .note.GNU-stack,"",@progbits
