// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Display the active combo box selection in a label.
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
    .asciz  "GtkComboBox"
.Ldestroy:
    .asciz  "destroy"

.Lcaption:
    .asciz  "here comes your choice"
.Lchanged:
    .asciz  "changed"
.Lubuntu:
    .asciz  "Ubuntu"
.Lmandriva:
    .asciz  "Mandriva"
.Lfedora:
    .asciz  "Fedora"
.Lmint:
    .asciz  "Mint"
.Lgentoo:
    .asciz  "Gentoo"
.Ldebian:
    .asciz  "Debian"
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
    bl      gtk_combo_box_text_new
    mov     x21, x0
    .irp    name, .Lubuntu, .Lmandriva, .Lfedora, .Lmint, .Lgentoo, .Ldebian
    mov     x0, x21
    adr     x1, \name
    bl      gtk_combo_box_text_append_text
    .endr
    mov     x0, x20
    mov     x1, x21
    mov     w2, #50
    mov     w3, #50
    bl      gtk_fixed_put

// The fixed container owns the selector and its result label.
    adr     x0, .Lcaption
    bl      gtk_label_new
    mov     x22, x0
    mov     x1, x0
    mov     x0, x20
    mov     w2, #50
    mov     w3, #110
    bl      gtk_fixed_put
    mov     x0, x21
    adr     x1, .Lchanged
    adr     x2, combo_select
    mov     x3, x22
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// Borrow selector x0 and label x1. The getter returns owned text or NULL.
// The label copies the string before g_free. Void, volatile state changes.
    .type   combo_select, %function
combo_select:
    stp     x19, x30, [sp, #-16]!
    mov     x19, x1
    bl      gtk_combo_box_text_get_active_text
    cbz     x0, .Ldone
    mov     x1, x0
    mov     x0, x19
    mov     x19, x1
    bl      gtk_label_set_text
    mov     x0, x19
    bl      g_free
.Ldone:
    ldp     x19, x30, [sp], #16
    ret
    .size   combo_select, .-combo_select


    .section .note.GNU-stack,"",%progbits
