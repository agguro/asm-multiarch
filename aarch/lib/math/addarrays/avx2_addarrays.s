// =============================================================================
// Project:      asm-linux-maintenance
// File:         avx2_addarrays.s
// Description:  Add 8 integers modulo 2^32 using 2 NEON registers per input.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Function:     avx2_addarrays
// Input:        x0 destination, x1 left, x2 right.
// Output:       Store sums in order. Either input can be the destination.
// Clobbers:     v0–v3.
    .global avx2_addarrays
    .type   avx2_addarrays, %function
avx2_addarrays:
    ld1     {v0.4s, v1.4s}, [x1]
    ld1     {v2.4s, v3.4s}, [x2]
    add     v0.4s, v0.4s, v2.4s
    add     v1.4s, v1.4s, v3.4s
    st1     {v0.4s, v1.4s}, [x0]
    ret
    .size   avx2_addarrays, .-avx2_addarrays

    .section .note.GNU-stack,"",%progbits
