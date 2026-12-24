# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2hex_vectors.s
# Author:       Aguas Guerreiro Roberto (agguro), original table versions
# Description:  Convert SIMD bytes to planar or interleaved uppercase hex.
# Architecture: RISC-V 64 | Linux RV64GC LP64D with V 1.0
# =============================================================================

    .section .rodata
    .balign 16
.Lconstants:
    .fill   32, 1, 15
    .fill   32, 1, 48
    .fill   32, 1, 57
    .fill   32, 1, 7

    .section .text
    .p2align 2
# Require V 1.0. Read count bytes at a1, write twice that at a0.
# Clobbers t0, t1, v0, v8-v21, vl and vtype. No terminator.
    .option push
    .option arch, +v
    .macro  vector name, count, table, planar
    .global \name
    .type   \name, @function
\name:
    li      t0, \count
    vsetvli zero, t0, e8, m2, ta, ma
    vle8.v  v8, (a1)
    .if     \table
    lla     t1, .Lconstants
    .irp    reg, v14,v16,v18,v20
    vle8.v  \reg, (t1)
    addi    t1, t1, 32
    .endr
    .else
    vmv.v.i v14, 15
    li      t1, 48
    vmv.v.x v16, t1
    li      t1, 57
    vmv.v.x v18, t1
    vmv.v.i v20, 7
    .endif
    vsrl.vi v10, v8, 4
    vand.vv v12, v8, v14
    .irp    digit, v10,v12
    vadd.vv \digit, \digit, v16
    vmsltu.vv v0, v18, \digit
    vadd.vv \digit, \digit, v20, v0.t
    .endr
    .if     \planar
    vse8.v  v10, (a0)
    add     t0, a0, t0
    vse8.v  v12, (t0)
    .else
    # LMUL 2 places the second segment in v12.
    vsseg2e8.v v10, (a0)
    .endif
    ret
    .size   \name, .-\name
    .endm
    vector  bin2hexascii_uint128, 16, 0, 1
    vector  bin2hexascii_uint256, 32, 0, 1
    vector  bin2hexascii_uint128_table, 16, 1, 1
    vector  bin2hexascii_uint256_table, 32, 1, 1
    vector  bin2hex_uint128, 16, 0, 0
    vector  bin2hex_uint256, 32, 0, 0
    .option pop

    .section .note.GNU-stack,"",@progbits
