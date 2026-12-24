# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2bcdU.s
# Author:       Aguas Guerreiro Roberto (agguro), original byte and dword paths
# Description:  Expand packed decimal nibbles to digit bytes, units first.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Insert each low nibble at a byte boundary. Leave remaining digits
# in a2 for the ten-digit case. All calls allow LP64D volatile state.
    .macro  unpack count
    mv      a2, a0
    li      a0, 0
    .set    .Lpos, 0
    .rept   \count
    andi    t0, a2, 15
    slli    t0, t0, .Lpos
    or      a0, a0, t0
    srli    a2, a2, 4
    .set    .Lpos, .Lpos+8
    .endr
    .endm

# Input occupies the low bits of a0. Return zero-padded bytes in a0.
    .macro  small bits, count
    .global bin2bcdU_uint\bits
    .type   bin2bcdU_uint\bits, @function
bin2bcdU_uint\bits:
    addi    sp, sp, -16
    sd      ra, 0(sp)
    call    bin2bcdP_uint\bits
    ld      ra, 0(sp)
    addi    sp, sp, 16
    unpack  \count
    ret
    .size   bin2bcdU_uint\bits, .-bin2bcdU_uint\bits
    .endm
    small   4, 2
    small   8, 3
    .global bin2bcd_uint8_unpacked
    .type   bin2bcd_uint8_unpacked, @function
    .set    bin2bcd_uint8_unpacked, bin2bcdU_uint8
    small   16, 5

# a0 addresses ten writable bytes and a1 four little-endian bytes.
# Save the destination above the single packed scratch limb. Return
# the same ten digit bytes in a1:a0, with unused bits cleared.
    .global bin2bcdU_uint32
    .type   bin2bcdU_uint32, @function
bin2bcdU_uint32:
    addi    sp, sp, -32
    sd      a0, 16(sp)
    sd      ra, 24(sp)
    li      a0, 4
    mv      a2, sp
    call    bin2bcdP_big
    ld      a3, 16(sp)
    ld      ra, 24(sp)
    addi    sp, sp, 32
    unpack  8
    andi    a1, a2, 15
    srli    a2, a2, 4
    slli    a2, a2, 8
    or      a1, a1, a2
    .irp    i, 0,1,2,3,4,5,6,7
    srli    t0, a0, (8*\i)
    sb      t0, \i(a3)
    .endr
    sb      a1, 8(a3)
    srli    t0, a1, 8
    sb      t0, 9(a3)
    ret
    .size   bin2bcdU_uint32, .-bin2bcdU_uint32

# Convert a0 into twenty bytes at a1. The high limb supplies the
# last four bytes. No terminator or register result.
    .global bin2bcdU_uint64
    .type   bin2bcdU_uint64, @function
bin2bcdU_uint64:
    addi    sp, sp, -16
    sd      a1, 0(sp)
    sd      ra, 8(sp)
    call    bin2bcdP_uint64
    ld      a3, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    .set    .Loffset, 0
    .rept   20
    .if     .Loffset == 16
    mv      a0, a1
    .endif
    andi    a2, a0, 15
    sb      a2, .Loffset(a3)
    srli    a0, a0, 4
    .set    .Loffset, .Loffset+1
    .endr
    ret
    .size   bin2bcdU_uint64, .-bin2bcdU_uint64

    .section .note.GNU-stack,"",@progbits
