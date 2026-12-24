# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd_x87.s
# Description:  Exchange signed integers with the ten-byte x87 decimal format.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Both routines take source a0 and destination a1, possibly unaligned.
# Only valid digits and magnitudes below 10^18 are supported. Integer
# operations leave floating-point state untouched. No register result.

# Read nine packed digit pairs from high to low, followed logically
# by the sign. Store a signed 64-bit integer. Clobbers a2–a7.
    .global fpubcdtohex
    .type   fpubcdtohex, @function
fpubcdtohex:
    li      a2, 0
    li      a3, 9
    li      a4, 10
    lbu     a5, 9(a0)
.Lpair:
    addi    a3, a3, -1
    add     a6, a3, a0
    lbu     a6, 0(a6)
    srli    a7, a6, 4
    andi    a6, a6, 15
    mul     a2, a2, a4
    add     a2, a2, a7
    mul     a2, a2, a4
    add     a2, a2, a6
    bnez    a3, .Lpair
    andi    a5, a5, 128
    beqz    a5, 1f
    neg     a2, a2              # Both signed zeros decode to zero
1:
    .irp    i, 0,1,2,3,4,5,6,7
    sb      a2, \i(a1)
    srli    a2, a2, 8
    .endr
    ret
    .size   fpubcdtohex, .-fpubcdtohex

# Convert the absolute signed quadword using the reciprocal encoder.
# The high limb needs only one byte. Preserve sign and destination
# across the call. Clobbers LP64D volatile state.
    .global fpuhextobcd
    .type   fpuhextobcd, @function
fpuhextobcd:
    li      a3, 0
    .irp    i, 7,6,5,4,3,2,1,0
    lbu     a2, \i(a0)
    slli    a3, a3, 8
    or      a3, a3, a2
    .endr
    mv      a0, a3
    srli    a2, a0, 56
    andi    a2, a2, 128
    bgez    a0, 2f
    neg     a0, a0
2:
    addi    sp, sp, -32
    sd      a1, 0(sp)
    sd      ra, 8(sp)
    sw      a2, 16(sp)
    call    bin2bcd_uint64
    lw      a2, 16(sp)
    ld      a3, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 32
    .irp    i, 0,1,2,3,4,5,6,7
    sb      a0, \i(a3)
    srli    a0, a0, 8
    .endr
    sb      a1, 8(a3)
    sb      a2, 9(a3)
    ret
    .size   fpuhextobcd, .-fpuhextobcd

    .section .note.GNU-stack,"",@progbits
