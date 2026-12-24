# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2bcd.s
# Author:       Aguas Guerreiro Roberto (agguro), original scalar and SIMD paths
# Description:  Reciprocal extraction and historical byte double dabble.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Read low source bits of a0, return units in the low nibble of a0.
# The 64-bit entry returns the upper four digits in a1. The dotted
# unpacked entry uses byte spacing. Clobbers a0–a7, t0 and t5.
    .global bin2bcd_uint4
    .type   bin2bcd_uint4, @function
bin2bcd_uint4:
    andi    a0, a0, 15
    addi    a1, a0, 6
    andi    t5, a1, 16              # Did the correction produce a ten?
    beqz    t5, 1f
    mv      a0, a1
1:
    ret
    .size   bin2bcd_uint4, .-bin2bcd_uint4

# Extract units and tens using the reciprocal of ten scaled by 2^35.
    .global bin2bcd_uint8
    .type   bin2bcd_uint8, @function
bin2bcd_uint8:
    andi    a1, a0, 255
    li      a2, 0xcccccccc
    addi    a2, a2, 1
    li      a3, 10
    li      a0, 0
    .irp    pos, 0, 4
    mul     a4, a1, a2
    srli    a4, a4, 35
    mul     a5, a4, a3
    sub     a5, a1, a5
    slli    t0, a5, \pos
    or      a0, a0, t0
    mv      a1, a4
    .endr
    slli    t0, a1, 8
    or      a0, a0, t0
    ret
    .size   bin2bcd_uint8, .-bin2bcd_uint8

# Divide twice by 100. In the remainder range 0–99, multiplying by
# 205 and shifting by eleven gives exact tens. Adding six per ten
# advances the radix to sixteen and packs the pair in one byte.
    .global bin2bcd_uint16
    .type   bin2bcd_uint16, @function
bin2bcd_uint16:
    slli    a1, a0, 48
    srli    a1, a1, 48
    li      a2, 0x51eb851f
    li      a3, 100
    li      a6, 205
    li      a7, 6
    li      a0, 0
    .irp    pos, 0, 8
    mul     a4, a1, a2
    srli    a4, a4, 37
    mul     a5, a4, a3
    sub     a5, a1, a5
    mul     a1, a5, a6
    srli    a1, a1, 11
    mul     a1, a1, a7
    add     a5, a5, a1
    slli    t0, a5, \pos
    or      a0, a0, t0
    mv      a1, a4
    .endr
    slli    t0, a1, 16
    or      a0, a0, t0
    ret
    .size   bin2bcd_uint16, .-bin2bcd_uint16

# Feed successive remainders into the top of an 80-bit shift register.
    .global bin2bcd_uint64
    .type   bin2bcd_uint64, @function
bin2bcd_uint64:
    mv      a2, a0
    li      a0, 0
    li      a1, 0
    li      a3, 0xcccccccccccccccc
    addi    a3, a3, 1
    li      a4, 10
    li      a5, 20
.Lextract:
    mulhu   a6, a2, a3
    srli    a6, a6, 3
    mul     a7, a6, a4
    sub     a7, a2, a7
    slli    t0, a1, 60
    srli    a0, a0, 4
    or      a0, a0, t0
    srli    a1, a1, 4
    slli    t0, a7, 12
    or      a1, a1, t0
    mv      a2, a6
    addi    a5, a5, -1
    bne     a5, zero, .Lextract
    ret
    .size   bin2bcd_uint64, .-bin2bcd_uint64

# All three historical entries process a full byte. Test units and
# tens separately before moving the next bit into bit zero.
    .macro  byte_step
    .irp    pos, 0, 4
    srli    a2, a0, \pos
    andi    a2, a2, 15
    sltiu   a2, a2, 5
    addi    a2, a2, -1
    andi    a2, a2, 3
    slli    a2, a2, \pos
    add     a0, a0, a2
    .endr
    srli    a2, a1, 63
    slli    a1, a1, 1
    slli    a0, a0, 1
    or      a0, a0, a2
    .endm

    .macro  byte_entry name, unroll, expand
    .global \name
    .type   \name, @function
\name:
    slli    a1, a0, 56
    li      a0, 0
    .if     \unroll
    .rept   8
    byte_step
    .endr
    .else
    li      a3, 8
.Lstep\@:
    byte_step
    addi    a3, a3, -1
    bne     a3, zero, .Lstep\@
    .endif
    .if     \expand
    andi    a1, a0, 0xf0
    li      a2, 0xf00
    and     a2, a0, a2
    andi    a0, a0, 15
    slli    t0, a1, 4
    or      a0, a0, t0
    slli    t0, a2, 8
    or      a0, a0, t0
    .endif
    ret
    .size   \name, .-\name
    .endm
    byte_entry bin2bcd_uint4.packed, 0, 0
    byte_entry bin2bcd_uint8.unpacked, 0, 1
    byte_entry bin2bcd_uint8_packed, 1, 0

    .section .note.GNU-stack,"",@progbits
