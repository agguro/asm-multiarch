// =============================================================================
// Project:      asm-linux-maintenance
// File:         addarrays.s
// Source:       nasm-archive/examples/avx/avxAddArrays/addarrays.asm
// Description:  Add two aligned groups of eight binary32 values.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 5
// AddArrays takes destination x0 and sources x1 and x2, each aligned
// to 32 bytes. Return no value. Exact aliasing with either input is safe.
// Require FP or FP plus ASIMD for the NEON build. Clobber v0-v3 and FPSR.
    .global AddArrays
    .type   AddArrays, %function
AddArrays:
    .ifdef  neon
    ldp     q0, q1, [x1]
    ldp     q2, q3, [x2]
    fadd    v0.4s, v0.4s, v2.4s
    fadd    v1.4s, v1.4s, v3.4s
    stp     q0, q1, [x0]
    .else
    .irp    offset, 0, 4, 8, 12, 16, 20, 24, 28
    ldr     s0, [x1, #\offset]
    ldr     s1, [x2, #\offset]
    fadd    s0, s0, s1
    str     s0, [x0, #\offset]
    .endr
    .endif
    ret
    .size   AddArrays, .-AddArrays

    .section .note.GNU-stack,"",%progbits
