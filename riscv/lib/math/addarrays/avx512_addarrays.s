# =============================================================================
# Project:      asm-linux-maintenance
# File:         avx512_addarrays.s
# Description:  Add 16 binary32 values with V 1.0 at LMUL 4.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Call only with V 1.0. Destination a0 and sources a1, a2 each span
# 16 elements. Exact output alias is safe. No result. Byte transfers
# preserve lane layout even at odd addresses on little-endian Linux.
# Clobber t0, v8-v15, vl and vtype and possibly fflags.
    .option push
    .option arch, +v
    .global avx512_addarrays
    .type   avx512_addarrays, @function
avx512_addarrays:
    li      t0, 64
    vsetvli zero, t0, e8, m4, ta, ma
    vle8.v  v8, (a1)
    vle8.v  v12, (a2)
    vsetivli zero, 16, e32, m4, ta, ma
    vfadd.vv v8, v8, v12
    vsetvli zero, t0, e8, m4, ta, ma
    vse8.v  v8, (a0)
    ret
    .size   avx512_addarrays, .-avx512_addarrays
    .option pop

    .section .note.GNU-stack,"",@progbits
