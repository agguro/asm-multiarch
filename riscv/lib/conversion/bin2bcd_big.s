# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2bcd_big.s
# Description:  Convert little-endian bytes by multiword double dabble.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Input a0 byte count, a1 source, a2 disjoint writable destination of
# 8 * ceil(155 * count / 1024) bytes. Return the low limb in a0 or zero
# without access outside counts 1..2^32-1. Clobber a3-a7 and t0-t4.
    .global bin2bcdP_big
    .type   bin2bcdP_big, @function
bin2bcdP_big:
    beqz    a0, .Linvalid
    srli    a3, a0, 32
    bnez    a3, .Linvalid
    li      a3, 155
    mul     a3, a0, a3
    addi    a3, a3, 1023
    srli    a3, a3, 10
    slli    a3, a3, 3
    add     a3, a3, a2
    mv      a4, a2
.Lclear:
    sb      zero, 0(a4)
    addi    a4, a4, 1
    bne     a4, a3, .Lclear
.Lbyte:
    addi    a0, a0, -1
    add     a5, a1, a0
    lbu     a5, 0(a5)
    li      a6, 8
.Lbit:
    srli    a7, a5, 7
    andi    a7, a7, 1
    slli    a5, a5, 1
    mv      a4, a2
.Lpair:
    # Correct two digits together. Byte accesses allow unaligned limbs.
    lbu     t0, 0(a4)
    addi    t1, t0, 0x33
    andi    t1, t1, 0x88
    srli    t2, t1, 2
    srli    t3, t1, 3
    add     t0, t0, t2
    add     t0, t0, t3
    slli    t4, t0, 1
    or      t4, t4, a7
    srli    a7, t0, 7
    sb      t4, 0(a4)
    addi    a4, a4, 1
    bne     a4, a3, .Lpair
    addi    a6, a6, -1
    bnez    a6, .Lbit
    bnez    a0, .Lbyte
    .irp    offset, 7,6,5,4,3,2,1,0
    lbu     t0, \offset(a2)
    slli    a0, a0, 8
    or      a0, a0, t0
    .endr
    ret
.Linvalid:
    li      a0, 0
    ret
    .size   bin2bcdP_big, .-bin2bcdP_big

    .section .note.GNU-stack,"",@progbits
