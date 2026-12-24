# =============================================================================
# Project:      asm-linux-maintenance
# File:         avx2_addarrays.s
# Description:  Add 8 integers modulo 2^32 with V 1.0 at LMUL 2.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Call only with V 1.0. Destination a0 and sources a1, a2 each span
# 8 elements. Exact output alias is safe. No result. Byte transfers
# preserve lane layout even at odd addresses on little-endian Linux.
# Clobber t0, v8-v15, vl and vtype.
    .option push
    .option arch, +v
    .global avx2_addarrays
    .type   avx2_addarrays, @function
avx2_addarrays:
    li      t0, 32
    vsetvli zero, t0, e8, m2, ta, ma
    vle8.v  v8, (a1)
    vle8.v  v12, (a2)
    vsetivli zero, 8, e32, m2, ta, ma
    vadd.vv  v8, v8, v12
    vsetvli zero, t0, e8, m2, ta, ma
    vse8.v  v8, (a0)
    ret
    .size   avx2_addarrays, .-avx2_addarrays
    .option pop

    .section .note.GNU-stack,"",@progbits
