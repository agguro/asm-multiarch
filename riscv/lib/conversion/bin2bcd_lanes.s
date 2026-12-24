# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2bcd_lanes.s
# Author:       Aguas Guerreiro Roberto (agguro), original table variants
# Description:  Return the units digit of each independent unsigned halfword.
# Architecture: RISC-V 64 | Linux RV64GC LP64D with V 1.0
# =============================================================================

    .section .rodata
    .balign 16
.Lconstants:
    .fill   16, 2, 0xcccd
    .fill   16, 2, 10

    .section .text
    .p2align 2
    .option push
    .option arch, +v
# Require V. Eight halfwords enter and leave in a1:a0. For sixteen,
# read 32 bytes at a1 and write 32 at a0. Access user spans as bytes
# to allow arbitrary alignment. Clobber t0, v8-v15, vl and vtype.
    .macro  lanes name, wide, table
    .global \name
    .type   \name, @function
\name:
    .if     \wide
    li      t0, 32
    vsetvli zero, t0, e8, m2, ta, ma
    vle8.v  v8, (a1)
    vsetivli zero, 16, e16, m2, ta, ma
    .else
    addi    sp, sp, -16
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    vsetivli zero, 8, e16, m2, ta, ma
    vle16.v v8, (sp)
    .endif
    .if     \table
    lla     t0, .Lconstants
    vle16.v v10, (t0)
    addi    t0, t0, 32
    vle16.v v12, (t0)
    .else
    li      t0, 0xcccd
    vmv.v.x v10, t0
    vmv.v.i v12, 10
    .endif
    # The high half of the unsigned product divided by eight is n/10.
    vmulhu.vv v14, v8, v10
    vsrl.vi v14, v14, 3
    vnmsac.vv v8, v14, v12
    .if     \wide
    li      t0, 32
    vsetvli zero, t0, e8, m2, ta, ma
    vse8.v  v8, (a0)
    .else
    vse16.v v8, (sp)
    ld      a0, 0(sp)
    ld      a1, 8(sp)
    addi    sp, sp, 16
    .endif
    ret
    .size   \name, .-\name
    .endm
    lanes   bin2bcd_uint128, 0, 0
    lanes   bin2bcd_uint128_table, 0, 1
    lanes   bin2bcd_uint256, 1, 0
    lanes   bin2bcd_uint256_table, 1, 1
    .option pop

    .section .note.GNU-stack,"",@progbits
