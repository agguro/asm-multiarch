// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Check bit callbacks, carry, slot identity and aligned stack.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .include "oop/bit.inc"
    .section .data
    bit_object sample
counts:
    .word   0, 0, 0
    .section .text
    .p2align 2
// Exercise all five methods and repeated assignment. Exit 1 for
// any callback count, value, stack or change flag disagreement.
    .global _start
    .type   _start, %function
_start:
    mov     x19, sp
    mov     x20, #42
    bit_bind sample, on_changed, changed
    bit_bind sample, on_set, set_hook
    bit_bind sample, on_reset, reset_hook
    bit_call sample, bit_set
    b.cc    .Lbad
    cbz     w0, .Lbad
    bit_call sample, bit_set
    b.cs    .Lbad
    bit_call sample, bit_reset
    b.cc    .Lbad
    cbnz    w0, .Lbad
    mov     w1, #1
    bit_call sample, bit_load
    b.cc    .Lbad
    bit_call sample, bit_invert
    b.cc    .Lbad
    bit_call sample, bit_get
    cbnz    w0, .Lbad
    cmp     sp, x19
    b.ne    .Lbad
    cmp     x20, #42
    b.ne    .Lbad
    adr     x9, counts
    ldp     w1, w2, [x9]
    ldr     w3, [x9, #8]
    cmp     w1, #4
    b.ne    .Lbad
    cmp     w2, #3
    b.ne    .Lbad
    cmp     w3, #2
    b.eq    .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Verify x0 and destroy flags and volatile arguments on return.
    .macro  hook name, offset
    .type   \name, %function
\name:
    adr     x9, sample
    cmp     x0, x9
    b.ne    .Lbad
    mov     x9, sp
    tst     x9, #15
    b.ne    .Lbad
    adr     x9, counts
    ldr     w1, [x9, #\offset]
    add     w1, w1, #1
    str     w1, [x9, #\offset]
    mov     x0, #-1
    mov     x1, #-1
    cmp     xzr, x0
    ret
    .size   \name, .-\name
    .endm
    hook    changed, 0
    hook    set_hook, 4
    hook    reset_hook, 8

    .section .note.GNU-stack,"",%progbits
