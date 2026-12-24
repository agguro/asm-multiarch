// =============================================================================
// Project:      asm-linux-maintenance
// File:         palindrome.s
// Author:       Agguro (original palindrome example)
// Description:  Compare mirrored byte pairs and return mismatch in carry.
// Architecture: AArch64 | Armv8-A Linux assembly with private flag result
// =============================================================================

    .section .text
    .p2align 2
// palindrome_check takes a terminated string in x0. Preserve x0 and x1.
// C=0 for a palindrome, C=1 otherwise. Other volatile registers may change.
// Consume carry immediately after the direct call.
    .global palindrome_check
    .type   palindrome_check, %function
palindrome_check:
    .cfi_startproc
    stp     x29, x30, [sp, #-32]!
    .cfi_adjust_cfa_offset 32
    .cfi_offset 29, -32
    .cfi_offset 30, -24
    mov     x29, sp
    stp     x0, x1, [sp, #16]
    bl      strlen
    mov     x4, x0
    ldp     x0, x1, [sp, #16]
    ldp     x29, x30, [sp], #32
    .cfi_restore 29
    .cfi_restore 30
    .cfi_adjust_cfa_offset -32
    mov     x2, x0
    add     x3, x0, x4
    b       .Lpairs
    .cfi_endproc
    .size   palindrome_check, .-palindrome_check

// Palindrome.check takes the string in x1. Inline length scan, same
// carry result. Save every scratch register the shared loop uses.
    .global Palindrome.check
    .type   Palindrome.check, %function
Palindrome.check:
    .cfi_startproc
    stp     x29, x30, [sp, #-64]!
    .cfi_adjust_cfa_offset 64
    .cfi_offset 29, -64
    .cfi_offset 30, -56
    mov     x29, sp
    stp     x2, x3, [sp, #16]
    stp     x4, x5, [sp, #32]
    str     x6, [sp, #48]
    mov     x2, x1
    mov     x3, x1
.Llength:
    ldrb    w5, [x3], #1
    cbnz    w5, .Llength
    sub     x3, x3, #1
    sub     x4, x3, x2
    bl      .Lpairs
    ldr     x6, [sp, #48]
    ldp     x4, x5, [sp, #32]
    ldp     x2, x3, [sp, #16]
    ldp     x29, x30, [sp], #64
    .cfi_restore 29
    .cfi_restore 30
    .cfi_adjust_cfa_offset -64
    ret
    .cfi_endproc
    .size   Palindrome.check, .-Palindrome.check

// Compare half of x4 bytes between x2 and exclusive end x3. Empty and
// one-byte inputs have no pairs. Clobbers x2–x6 and NZCV.
    .type   .Lpairs, %function
.Lpairs:
    lsr     x4, x4, #1
    cbz     x4, .Lequal
.Lpair:
    ldrb    w5, [x2], #1
    ldrb    w6, [x3, #-1]!
    cmp     w5, w6
    b.ne    .Ldifferent
    subs    x4, x4, #1
    b.ne    .Lpair
.Lequal:
    cmn     xzr, xzr                // Zero plus zero clears carry
    ret
.Ldifferent:
    cmp     xzr, xzr                // Equal subtraction has no borrow
    ret
    .size   .Lpairs, .-.Lpairs

    .section .note.GNU-stack,"",%progbits
