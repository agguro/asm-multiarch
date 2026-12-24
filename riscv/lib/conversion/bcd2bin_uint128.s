# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2bin_uint128.s
# Description:  Combine two 16-digit decimal groups into one 128-bit integer.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a1:a0 valid packed BCD to a1:a0 unsigned integer. Scalar alternate
# calls the 64-bit decoder twice. Clobbers volatile state.
    .global bcd2bin_uint128_scalar
    .type   bcd2bin_uint128_scalar, @function
bcd2bin_uint128_scalar:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    sd      a1, 0(sp)
    call    bcd2bin_uint64
    ld      a1, 0(sp)
    sd      a0, 0(sp)
    mv      a0, a1
    call    bcd2bin_uint64
    mv      a3, a0
    ld      a2, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    j       .Ljoin
    .size   bcd2bin_uint128_scalar, .-bcd2bin_uint128_scalar

# Same input and result, requires V 1.0. Clobbers volatile state.
# Convert sixteen pairs in parallel before reducing two base-100 groups.
    .global bcd2bin_uint128
    .type   bcd2bin_uint128, @function
bcd2bin_uint128:
    .option push
    .option arch, +v
    addi    sp, sp, -16
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    vsetivli zero, 16, e8, m1, ta, ma
    vle8.v  v8, (sp)
    vand.vi v9, v8, 15
    vsrl.vi v10, v8, 4
    li      t0, 10
    vmacc.vx v9, t0, v10
    vse8.v  v9, (sp)
    .option pop
    li      a2, 0
    li      a3, 0
    li      t0, 100
    .irp    i, 7,6,5,4,3,2,1,0
    lbu     t1, \i(sp)
    lbu     t2, (8+\i)(sp)
    mul     a2, a2, t0
    mul     a3, a3, t0
    add     a2, a2, t1
    add     a3, a3, t2
    .endr
    addi    sp, sp, 16
.Ljoin:
    li      t0, 10000000000000000
    mulhu   a1, a3, t0
    mul     a0, a3, t0
    add     a0, a0, a2
    sltu    t1, a0, a2
    add     a1, a1, t1
    ret
    .size   bcd2bin_uint128, .-bcd2bin_uint128

    .section .note.GNU-stack,"",@progbits
