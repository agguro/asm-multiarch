// =============================================================================
// Project:      asm-linux-maintenance
// File:         sse_addarrays.s
// Description:  Add 4 binary32 values using 1 NEON register per input.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Function:     sse_addarrays
// Input:        x0 destination, x1 left, x2 right.
// Output:       Store sums in order. Either input can be the destination.
// Clobbers:     v0–v1 and FPSR.
    .global sse_addarrays
    .type   sse_addarrays, %function
sse_addarrays:
    ld1     {v0.4s}, [x1]
    ld1     {v1.4s}, [x2]
    fadd    v0.4s, v0.4s, v1.4s
    st1     {v0.4s}, [x0]
    ret
    .size   sse_addarrays, .-sse_addarrays

    .section .note.GNU-stack,"",%progbits
