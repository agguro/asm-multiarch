// =============================================================================
// Project:      asm-linux-maintenance
// File:         merge_shuffle.s
// Description:  Recurse over halves then conditionally swap with the midpoint.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Shuffle x1 writable bytes at x0. No access below two bytes. No result.
// Uses x0–x6, NZCV and 32 bytes per nontrivial range, O(log n) depth.
// Live timing samples require user access to the virtual counter.
    .global merge_shuffle
    .type   merge_shuffle, %function
merge_shuffle:
    .cfi_startproc
.Lrecurse:
    cmp     x1, #2
    b.lo    .Ldone
    stp     x29, x30, [sp, #-32]!
    .cfi_adjust_cfa_offset 32
    .cfi_offset 29, -32
    .cfi_offset 30, -24
    mov     x29, sp
    stp     x0, x1, [sp, #16]
    lsr     x1, x1, #1
    bl      .Lrecurse
    ldp     x0, x1, [sp, #16]
    add     x0, x0, x1, lsr #1
    sub     x1, x1, x1, lsr #1      // Right half takes an odd extra byte
    bl      .Lrecurse
    ldp     x0, x1, [sp, #16]
    lsr     x2, x1, #1
.Lmerge:
    sub     x1, x1, #1
    .ifdef  TEST_TICK
    mov     w3, #TEST_TICK
    .else
    mrs     x3, cntvct_el0
    .endif
    tbz     w3, #0, .Lnext
    ldrb    w4, [x0, x1]
    ldrb    w5, [x0, x2]
    strb    w4, [x0, x2]
    strb    w5, [x0, x1]
.Lnext:
    cbnz    x1, .Lmerge
    ldp     x29, x30, [sp], #32
    .cfi_restore 29
    .cfi_restore 30
    .cfi_adjust_cfa_offset -32
.Ldone:
    ret
    .cfi_endproc
    .size   merge_shuffle, .-merge_shuffle

    .section .note.GNU-stack,"",%progbits
