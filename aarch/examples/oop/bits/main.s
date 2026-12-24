// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Two independent bit objects with change, set and reset events.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "oop/bit.inc"
    .include "linux.inc"

    .section .data
    bit_object a
    bit_object b

    .section .rodata
changed:
    .ascii  "bit a has changed - "
    .equ    changed_len, .-changed
set_text:
    .ascii  "bit a is set\n"
    .equ    set_text_len, .-set_text
reset_text:
    .ascii  "bit a is reset\n"
    .equ    reset_text_len, .-reset_text
changed_b:
    .ascii  "bit b has changed - "
set_b:
    .ascii  "bit b is set\n"
reset_b:
    .ascii  "bit b is reset\n"

    .section .text
    .global _start
    .type   _start, %function
_start:
    .irp    obj, a, b
    bit_bind \obj, on_changed, notify_changed
    bit_bind \obj, on_set, notify_set
    bit_bind \obj, on_reset, notify_reset
    .endr

    bit_call a, bit_set
    b.cc    .Lerror
    bit_call a, bit_invert
    b.cc    .Lerror
    bit_call a, bit_reset
    b.cs      .Lerror
    bit_call a, bit_invert
    b.cc    .Lerror
    bit_call a, bit_get
    cmp     w0, #1
    b.ne    .Lerror
    mov     w1, #1
    bit_call a, bit_load
    b.cs      .Lerror

    bit_call b, bit_set
    b.cc    .Lerror
    bit_call b, bit_reset
    b.cc    .Lerror
    bit_call b, bit_invert
    b.cc    .Lerror
    bit_call b, bit_invert
    b.cc    .Lerror
    bit_call b, bit_get
    cmp     w0, #0
    b.ne    .Lerror
    mov     w1, #0
    bit_call b, bit_load
    b.cs      .Lerror
    mov     w0, #0
    b       .Lexit
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Each handler receives the object pointer in x0. Select equal-length
// messages by identity. A failed write exits immediately with status 1.
    .macro  notify event, left, right
    .type   \event, %function
\event:
    adr     x1, \left
    adr     x2, \right
    adr     x3, b
    cmp     x0, x3
    csel    x1, x2, x1, eq
    mov     x2, #\left\()_len
    b       .Lmessage
    .size   \event, .-\event
    .endm
    notify  notify_changed, changed, changed_b
    notify  notify_set, set_text, set_b
    notify  notify_reset, reset_text, reset_b
.Lmessage:
    str     x30, [sp, #-16]!
    mov     w0, #STDOUT
    bl      write_span
    ldr     x30, [sp], #16
    tbnz    x0, #63, .Lerror
    ret

    .section .note.GNU-stack,"",%progbits
