// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Verify the actual status callback using target snprintf.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "main.s"
    .section .rodata
long_label:
    .fill   241, 1, 65
    .byte   0
    .section .text.probe,"ax",%progbits
    .p2align 2
// Process entry. Simulate both buttons and a 256-character formatted
// message which must be suppressed. The test compares complete output.
    .global probe
    .type   probe, %function
probe:
    adr     x0, .Lcontext_id
    mov     w1, #93
    str     w1, [x0]
    .irp    label, .Lok, .Lapply, long_label
    adr     x0, \label
    mov     x1, #17
    bl      pressed
    .endr
    mov     w0, wzr
    bl      exit
    .size   probe, .-probe

// Test buttons are their own label pointers. Invalidate volatile x1.
    .type   gtk_button_get_label, %function
gtk_button_get_label:
    mov     x1, xzr
    ret
    .size   gtk_button_get_label, .-gtk_button_get_label

// x0 synthetic bar, w1 context and x2 text. Print accepted messages only.
    .type   gtk_statusbar_push, %function
gtk_statusbar_push:
    cmp     x0, #17
    b.ne    .Lbad
    cmp     w1, #93
    b.ne    .Lbad
    mov     x0, x2
    b       puts
.Lbad:
    mov     w0, #1
    bl      exit
    .size   gtk_statusbar_push, .-gtk_statusbar_push

    .section .note.GNU-stack,"",%progbits
