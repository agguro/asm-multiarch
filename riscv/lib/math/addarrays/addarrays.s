# =============================================================================
# Project:      asm-linux-maintenance
# File:         addarrays.s
# Source:       nasm-archive/examples/avx/avxAddArrays/addarrays.asm
# Description:  Add two aligned groups of eight binary32 values.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 5
# AddArrays takes destination a0 and sources a1 and a2, each aligned
# to 32 bytes. Return no value. Exact aliasing with either input is safe.
# Use dynamic rounding. Clobber ft0, ft1 or v8-v11, vl and vtype.
# Both variants may set floating-point exception flags.
    .global AddArrays
    .type   AddArrays, @function
AddArrays:
    .ifdef  vector
    .option push
    .option arch, +v
    vsetivli zero, 8, e32, m2, ta, ma
    vle32.v v8, (a1)
    vle32.v v10, (a2)
    vfadd.vv v8, v8, v10
    vse32.v v8, (a0)
    .option pop
    .else
    .irp    offset, 0,4,8,12,16,20,24,28
    flw     ft0, \offset(a1)
    flw     ft1, \offset(a2)
    fadd.s  ft0, ft0, ft1
    fsw     ft0, \offset(a0)
    .endr
    .endif
    ret
    .size   AddArrays, .-AddArrays

    .section .note.GNU-stack,"",@progbits
