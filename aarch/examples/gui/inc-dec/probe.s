// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Verify callback formatting with target libc and a text sink.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "main.s"
    .section .text.probe,"ax",%progbits
    .p2align 2
// Process entry. Supply synthetic state and a widget token. The harness
// compares all emitted strings and requires exit zero.
    .global probe
    .type   probe, %function
probe:
    .irp    operation, refresh, Increase, Decrease, Decrease
    mov     x1, #17
    bl      \operation
    .endr
    adr     x0, .Lcount
    mov     x2, #0x7fffffffffffffff
    str     x2, [x0]
    mov     x1, #17
    bl      Increase
    mov     x1, #17
    bl      Decrease
    mov     w0, wzr
    bl      exit
.Lbad:
    mov     w0, #1
    bl      exit
    .size   probe, .-probe

// Validate the token in x0 and print borrowed text x1 immediately.
    .type   gtk_label_set_text, %function
gtk_label_set_text:
    cmp     x0, #17
    b.ne    .Lbad
    mov     x0, x1
    b       puts
    .size   gtk_label_set_text, .-gtk_label_set_text

    .section .note.GNU-stack,"",%progbits
