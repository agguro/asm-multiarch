// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Place three buttons in a GtkFixed container.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 290
    .equ    HEIGHT, 200
    .section .rodata
.Ltitle:
    .asciz  "gtkfixed"
.Ldestroy:
    .asciz  "destroy"

.Lfirst:
    .asciz  "button1"
.Lsecond:
    .asciz  "button2"
.Lthird:
    .asciz  "button3"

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
    bl      gtk_fixed_new
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_container_add

// Preserve insertion order independently of distance from the origin.
    adr     x0, .Lfirst
    mov     w1, #150
    mov     w2, #50
    bl      place
    adr     x0, .Lsecond
    mov     w1, #15
    mov     w2, #15
    bl      place
    adr     x0, .Lthird
    mov     w1, #100
    mov     w2, #100
    bl      place
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// Private helper. x0 caption, w1 and w2 upper-left offsets in container
// x20. Add an 80 by 35 button. Void return, volatile state changes.
    .type   place, %function
place:
    stp     x19, x30, [sp, #-32]!
    stp     w1, w2, [sp, #16]
    bl      gtk_button_new_with_label
    mov     x19, x0
    mov     x1, x0
    mov     x0, x20
    ldp     w2, w3, [sp, #16]
    bl      gtk_fixed_put
    mov     x0, x19
    mov     w1, #80
    mov     w2, #35
    ldp     x19, x30, [sp], #32
    b       gtk_widget_set_size_request
    .size   place, .-place


    .section .note.GNU-stack,"",%progbits
