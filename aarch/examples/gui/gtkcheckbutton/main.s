// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Toggle a window title with an initially active check button.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 500
    .equ    HEIGHT, 300
    .section .rodata
.Ltitle:
    .asciz  "GtkCheckButton"
.Ldestroy:
    .asciz  "destroy"

.Lcaption:
    .asciz  "Show title"
.Lempty:
    .asciz  ""
.Lclicked:
    .asciz  "clicked"

    .section .text

    .p2align 2
// Linux initial stack supplies arguments. x19 retains the window until
// destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, %function
_start:
    gtk_start
    mov     w0, #GTK_WINDOW_TOPLEVEL
    bl      gtk_window_new
    mov     x19, x0
    mov     x0, x19
    adr     x1, .Ltitle
    bl      gtk_window_set_title
    mov     x0, x19
    mov     w1, #WIDTH
    mov     w2, #HEIGHT
    bl      gtk_window_set_default_size
    mov     x0, x19
    mov     w1, #GTK_WIN_POS_CENTER
    bl      gtk_window_set_position
    gtk_set_logo
    bl      gtk_fixed_new
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_container_add
    adr     x0, .Lcaption
    bl      gtk_check_button_new_with_label
    mov     x21, x0
    mov     w1, #1
    bl      gtk_toggle_button_set_active
    mov     x0, x21
    mov     w1, #1
    bl      gtk_widget_set_can_focus

// Start with a visible title before installing the click handler.
    mov     x0, x21
    adr     x1, .Lclicked
    adr     x2, toggle_title
    mov     x3, x19
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    mov     x0, x20
    mov     x1, x21
    mov     w2, #50
    mov     w3, #50
    bl      gtk_fixed_put
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// Borrow the check button in x0 and its parent in x1. Tail-call the
// title setter. Void return, AAPCS64 volatile state changes.
    .type   toggle_title, %function
toggle_title:
    stp     x1, x30, [sp, #-16]!
    bl      gtk_toggle_button_get_active
    cmp     w0, #0
    ldp     x0, x30, [sp], #16
    adr     x1, .Ltitle
    adr     x2, .Lempty
    csel    x1, x1, x2, ne
    b       gtk_window_set_title
    .size   toggle_title, .-toggle_title


    .section .note.GNU-stack,"",%progbits
