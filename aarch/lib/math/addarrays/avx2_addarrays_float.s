// =============================================================================
// Project:      asm-linux-maintenance
// File:         avx2_addarrays_float.s
// Description:  Add independent slices in eight-float blocks and a scalar tail.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Input: x0 destination, x1 left, x2 right, x3 binary32 count.
// Output: exact destination alias allowed. Clobbers x0–x4, v0–v3, FPSR, NZCV.
    .global avx2_addarrays_float
    .type   avx2_addarrays_float, %function
avx2_addarrays_float:
    lsr     x4, x3, #3
    cbz     x4, .Ltail
.Lblock:
    ldp     q0, q1, [x1], #32
    ldp     q2, q3, [x2], #32
    fadd    v0.4s, v0.4s, v2.4s
    fadd    v1.4s, v1.4s, v3.4s
    stp     q0, q1, [x0], #32
    subs    x4, x4, #1
    b.ne    .Lblock
.Ltail:
    ands    x3, x3, #7
    b.eq    .Ldone
.Lsingle:
    ldr     s0, [x1], #4
    ldr     s1, [x2], #4
    fadd    s0, s0, s1
    str     s0, [x0], #4
    subs    x3, x3, #1
    b.ne    .Lsingle
.Ldone:
    ret
    .size   avx2_addarrays_float, .-avx2_addarrays_float

    .section .note.GNU-stack,"",%progbits
