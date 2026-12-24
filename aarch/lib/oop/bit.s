// =============================================================================
// Project:      asm-linux-maintenance
// File:         bit.s
// Description:  Single bit with indirect methods and three optional callbacks.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "oop/bit.inc"
    .section .text
    .p2align 2
// Each method receives its own slot address in x0. BITGet changes
// only x0 and returns the current value without sending an event.
    .global BITGet
    .type   BITGet, %function
BITGet:
    ldurb   w0, [x0, #-bit_get]
    ret
    .size   BITGet, .-BITGet

// Mutators return the new value in w0 and a change flag in carry.
// BITLoad expects zero or one in w1. Volatile registers may change.
    .global BITSet
    .type   BITSet, %function
BITSet:
    sub     x0, x0, #bit_set
    mov     w1, #1
    b       .Lupdate
    .size   BITSet, .-BITSet

    .global BITReset
    .type   BITReset, %function
BITReset:
    sub     x0, x0, #bit_reset
    mov     w1, #0
    b       .Lupdate
    .size   BITReset, .-BITReset

    .global BITLoad
    .type   BITLoad, %function
BITLoad:
    sub     x0, x0, #bit_load
    b       .Lupdate
    .size   BITLoad, .-BITLoad

    .global BITInvert
    .type   BITInvert, %function
BITInvert:
    sub     x0, x0, #bit_invert
    ldrb    w1, [x0]
    eor     w1, w1, #1
    b       .Lupdate
    .size   BITInvert, .-BITInvert

// Save the instance and predicate across callbacks. A repeated load
// still sends its state event. Null slots skip the corresponding call.
    .type   .Lupdate, %function
.Lupdate:
    stp     x19, x20, [sp, #-32]!
    str     x30, [sp, #16]
    mov     x19, x0
    ldrb    w2, [x0]
    cmp     w1, w2
    cset    w20, ne
    b.eq    .Lnotify
    strb    w1, [x0]
    ldr     x9, [x0, #on_changed]
    cbz     x9, .Lnotify
    blr     x9
.Lnotify:
    mov     x0, x19
    ldrb    w2, [x0]
    ldp     x9, x10, [x0, #on_set]
    cmp     w2, #0
    csel    x9, x9, x10, ne
    cbz     x9, .Lreturn
    blr     x9
.Lreturn:
    ldrb    w0, [x19]
    cmp     w20, #1
    ldr     x30, [sp, #16]
    ldp     x19, x20, [sp], #32
    ret
    .size   .Lupdate, .-.Lupdate

    .section .note.GNU-stack,"",%progbits
