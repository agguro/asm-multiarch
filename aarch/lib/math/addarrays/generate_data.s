// =============================================================================
// Project:      asm-linux-maintenance
// File:         generate_data.s
// Description:  Broadcast a binary32 value into pairs of NEON vectors.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Input: x0 output, x1 float count, s0 fill value.
// Output: fill exactly x1 elements. Clobbers x0–x2, v0 and NZCV.
    .global generate_data
    .type   generate_data, %function
generate_data:
    dup     v0.4s, v0.s[0]
    lsr     x2, x1, #3
    cbz     x2, .Ltail
.Lblock:
    stp     q0, q0, [x0], #32
    subs    x2, x2, #1
    b.ne    .Lblock
.Ltail:
    ands    x1, x1, #7
    b.eq    .Ldone
.Lsingle:
    str     s0, [x0], #4
    subs    x1, x1, #1
    b.ne    .Lsingle
.Ldone:
    ret
    .size   generate_data, .-generate_data

    .section .note.GNU-stack,"",%progbits
