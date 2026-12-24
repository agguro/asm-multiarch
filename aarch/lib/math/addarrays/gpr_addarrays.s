// =============================================================================
// Project:      asm-linux-maintenance
// File:         gpr_addarrays.s
// Description:  Add 64-bit integers modulo 2^64 with general registers.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Function:     gpr_addarrays
// Input:        x0 destination, x1 left, x2 right, x3 element count.
// Output:       Store sums in order. Either input can be the destination.
// Clobbers:     x0–x5 and NZCV.
    .global gpr_addarrays
    .type   gpr_addarrays, %function
gpr_addarrays:
    cbz     x3, .Ldone
.Lpair:
    ldr     x4, [x1], #8
    ldr     x5, [x2], #8
    add     x4, x4, x5
    str     x4, [x0], #8
    subs    x3, x3, #1
    b.ne    .Lpair
.Ldone:
    ret
    .size   gpr_addarrays, .-gpr_addarrays

    .section .note.GNU-stack,"",%progbits
