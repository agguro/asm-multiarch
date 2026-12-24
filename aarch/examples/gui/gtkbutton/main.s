// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Display a Quit button and a memory-loaded PNG icon.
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
    .asciz  "GtkButton"
.Ldestroy:
    .asciz  "destroy"

.Lcaption:
    .asciz  "Quit"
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
    bl      gtk_button_new_with_label
    mov     x21, x0
    mov     w1, #80
    mov     w2, #35
    bl      gtk_widget_set_size_request

// G_CONNECT_SWAPPED makes the window the first argument of destroy.
// Both Quit and the window manager then trigger the same loop exit.
    mov     x0, x21
    adr     x1, .Lclicked
    adrp    x2, :got:gtk_widget_destroy
    ldr     x2, [x2, :got_lo12:gtk_widget_destroy]
    mov     x3, x19
    mov     x4, xzr
    mov     w5, #2
    bl      g_signal_connect_data
    mov     x0, x20
    mov     x1, x21
    mov     w2, #50
    mov     w3, #50
    bl      gtk_fixed_put
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
