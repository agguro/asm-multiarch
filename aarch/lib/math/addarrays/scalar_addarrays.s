// =============================================================================
// Project:      asm-linux-maintenance
// File:         scalar_addarrays.s
// Description:  Add binary32 elements directly with scalar FADD.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Function:     scalar_addarrays
// Input:        x0 destination, x1 left, x2 right, x3 element count.
// Output:       Store sums in order. Either input can be the destination.
// Clobbers:     x0–x3, v0, v1, FPSR and NZCV.
    .global scalar_addarrays
    .type   scalar_addarrays, %function
scalar_addarrays:
    cbz     x3, .Ldone
.Lpair:
    ldr     s0, [x1], #4
    ldr     s1, [x2], #4
    fadd    s0, s0, s1
    str     s0, [x0], #4
    subs    x3, x3, #1
    b.ne    .Lpair
.Ldone:
    ret
    .size   scalar_addarrays, .-scalar_addarrays

    .section .note.GNU-stack,"",%progbits
