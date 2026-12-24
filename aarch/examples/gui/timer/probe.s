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
    .irp    state, 0, 1, 0
    mov     w0, #\state
    mov     x1, #17
    bl      toggle
    mov     w0, #\state
    bl      tick
    cmp     w0, #1
    b.ne    .Lbad
    .endr
    mov     w0, wzr
    bl      exit
.Lbad:
    mov     w0, #1
    bl      exit
    .size   probe, .-probe

// Validate the token in x0 and print borrowed text x1 immediately.
    .type   gtk_window_set_title, %function
gtk_window_set_title:
    cmp     x0, #17
    b.ne    .Lbad
    mov     x0, x1
    b       puts
    .size   gtk_window_set_title, .-gtk_window_set_title

    .section .note.GNU-stack,"",%progbits

    .section .text.probe,"ax",%progbits
// Synthetic checkbox token is the state itself. Poison the context.
    .type   gtk_toggle_button_get_active, %function
gtk_toggle_button_get_active:
    mov     x1, xzr
    ret
    .size   gtk_toggle_button_get_active, .-gtk_toggle_button_get_active

// The tick supplies a fixed literal with its own newline.
    .type   g_print, %function
g_print:
    b       printf
    .size   g_print, .-g_print
