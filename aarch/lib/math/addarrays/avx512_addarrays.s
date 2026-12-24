// =============================================================================
// Project:      asm-linux-maintenance
// File:         avx512_addarrays.s
// Description:  Add 16 binary32 values using 4 NEON registers per input.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Function:     avx512_addarrays
// Input:        x0 destination, x1 left, x2 right.
// Output:       Store sums in order. Either input can be the destination.
// Clobbers:     v0–v7 and FPSR.
    .global avx512_addarrays
    .type   avx512_addarrays, %function
avx512_addarrays:
    ld1     {v0.4s, v1.4s, v2.4s, v3.4s}, [x1]
    ld1     {v4.4s, v5.4s, v6.4s, v7.4s}, [x2]
    fadd    v0.4s, v0.4s, v4.4s
    fadd    v1.4s, v1.4s, v5.4s
    fadd    v2.4s, v2.4s, v6.4s
    fadd    v3.4s, v3.4s, v7.4s
    st1     {v0.4s, v1.4s, v2.4s, v3.4s}, [x0]
    ret
    .size   avx512_addarrays, .-avx512_addarrays

    .section .note.GNU-stack,"",%progbits
