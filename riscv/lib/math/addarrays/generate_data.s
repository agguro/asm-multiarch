# =============================================================================
# Project:      asm-linux-maintenance
# File:         generate_data.s
# Description:  Broadcast a binary32 value into blocks of eight elements.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# V 1.0. Fill a1 floats at a0 with fa0. No result. Allow a0-a2,
# v8-v9, vl and vtype to change. The last seven elements use FSW.
    .option push
    .option arch, +v
    .global generate_data
    .type   generate_data, @function
generate_data:
    srli    a2, a1, 3
    beqz    a2, .Ltail
    vsetivli zero, 8, e32, m2, ta, ma
    vfmv.v.f v8, fa0
.Lblock:
    vse32.v v8, (a0)
    addi    a0, a0, 32
    addi    a2, a2, -1
    bnez    a2, .Lblock
.Ltail:
    andi    a1, a1, 7
    beqz    a1, .Ldone
.Lsingle:
    fsw     fa0, 0(a0)
    addi    a0, a0, 4
    addi    a1, a1, -1
    bnez    a1, .Lsingle
.Ldone:
    ret
    .size   generate_data, .-generate_data
    .option pop
    .section .note.GNU-stack,"",@progbits
