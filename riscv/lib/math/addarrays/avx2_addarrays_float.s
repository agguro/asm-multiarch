# =============================================================================
# Project:      asm-linux-maintenance
# File:         avx2_addarrays_float.s
# Description:  Add independent slices in eight-float blocks and a scalar tail.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# V 1.0. Destination a0, left a1, right a2, binary32 count a3.
# Exact aliases allowed. No result. May change a0-a4, ft0, ft1,
# v8-v11, vl, vtype and fflags. Pointers must be four-byte aligned.
    .option push
    .option arch, +v
    .global avx2_addarrays_float
    .type   avx2_addarrays_float, @function
avx2_addarrays_float:
    srli    a4, a3, 3
    beqz    a4, .Ltail
    vsetivli zero, 8, e32, m2, ta, ma
.Lblock:
    vle32.v v8, (a1)
    vle32.v v10, (a2)
    vfadd.vv v8, v8, v10
    vse32.v v8, (a0)
    addi    a0, a0, 32
    addi    a1, a1, 32
    addi    a2, a2, 32
    addi    a4, a4, -1
    bnez    a4, .Lblock
.Ltail:
    andi    a3, a3, 7
    beqz    a3, .Ldone
.Lsingle:
    flw     ft0, 0(a1)
    flw     ft1, 0(a2)
    fadd.s  ft0, ft0, ft1
    fsw     ft0, 0(a0)
    addi    a0, a0, 4
    addi    a1, a1, 4
    addi    a2, a2, 4
    addi    a3, a3, -1
    bnez    a3, .Lsingle
.Ldone:
    ret
    .size   avx2_addarrays_float, .-avx2_addarrays_float
    .option pop
    .section .note.GNU-stack,"",@progbits
