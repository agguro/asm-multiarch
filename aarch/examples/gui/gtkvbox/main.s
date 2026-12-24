// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Use a vertical GtkBox and a common title callback.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 230
    .equ    HEIGHT, 250
    .section .rodata
.Ltitle:
    .asciz  "GtkVBox"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lsettings:
    .asciz  "Settings"
.Laccounts:
    .asciz  "Accounts"
.Lloans:
    .asciz  "Loans"
.Lcash:
    .asciz  "Cash"
.Ldebts:
    .asciz  "Debts"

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
    mov     x0, x19
    mov     w1, #5
    bl      gtk_container_set_border_width
    mov     w0, #1                  // Vertical orientation
    mov     w1, #1
    bl      gtk_box_new
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_container_add

// Divide extra space evenly. Each button borrows the same parent window
// as its signal context and supplies its own caption at click time.
    .irp    label, .Lsettings, .Laccounts, .Lloans, .Lcash, .Ldebts
    adr     x0, \label
    bl      gtk_button_new_with_label
    mov     x21, x0
    mov     x1, x0
    mov     x0, x20
    mov     w2, #1
    mov     w3, #1
    mov     w4, wzr
    bl      gtk_box_pack_start
    mov     x0, x21
    adr     x1, .Lclicked
    adr     x2, on_button_clicked
    mov     x3, x19
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    .endr
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// x0 clicked button, x1 parent. Use the borrowed label immediately.
// Void return, AAPCS64 volatile state changes.
    .type   on_button_clicked, %function
on_button_clicked:
    stp     x1, x30, [sp, #-16]!
    bl      gtk_button_get_label
    mov     x1, x0
    ldp     x0, x30, [sp], #16
    b       gtk_window_set_title
    .size   on_button_clicked, .-on_button_clicked


    .section .note.GNU-stack,"",%progbits
