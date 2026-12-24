// =============================================================================
// Project:      asm-linux-maintenance
// File:         fpu_addarrays.s
// Description:  Widen binary32 to binary64 before addition and narrow once on store.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Function:     fpu_addarrays
// Input:        x0 destination, x1 left, x2 right, x3 element count.
// Output:       Store sums in order. Either input can be the destination.
// Clobbers:     x0–x3, v0, v1, FPSR and NZCV.
    .global fpu_addarrays
    .type   fpu_addarrays, %function
fpu_addarrays:
    cbz     x3, .Ldone
.Lpair:
    ldr     s0, [x1], #4
    ldr     s1, [x2], #4
    fcvt    d0, s0
    fcvt    d1, s1
    fadd    d0, d0, d1
    fcvt    s0, d0
    str     s0, [x0], #4
    subs    x3, x3, #1
    b.ne    .Lpair
.Ldone:
    ret
    .size   fpu_addarrays, .-fpu_addarrays

    .section .note.GNU-stack,"",%progbits
