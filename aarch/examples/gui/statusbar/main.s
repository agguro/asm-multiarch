// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Show or hide a status bar from a View menu check item.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_menu.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 250
    .equ    HEIGHT, 200
    .section .rodata
.Ltitle:
    .asciz  "menu"
.Ldestroy:
    .asciz  "destroy"

.Lactivate:
    .asciz  "activate"
.Lmenu_label:
    .asciz  "View"
.Lcaption:
    .asciz  "View statusbar"
    .equ    GTK_ORIENTATION_VERTICAL, 1
.Lpath:
    .asciz  "../gtk3/resources/pictures/logo.png"

    .section .text

    .p2align 2
// Linux initial stack supplies arguments. x19 retains the window until
// destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, %function
_start:
    gtk_menu_window
// The initial check mark agrees with show_all before signal connection.
    adr     x0, .Lcaption
    bl      gtk_check_menu_item_new_with_label
    mov     x22, x0
    mov     w1, #1
    bl      gtk_check_menu_item_set_active
    mov     x0, x21
    mov     x1, x22
    bl      gtk_menu_shell_append
    bl      gtk_statusbar_new
    mov     x23, x0
    mov     w1, wzr
    adr     x2, .Lcaption
    bl      gtk_statusbar_push
    mov     x0, x20
    mov     x1, x23
    mov     w2, wzr
    mov     w3, wzr
    mov     w4, #1
    bl      gtk_box_pack_end
    mov     x0, x22
    adr     x1, .Lactivate
    adr     x2, toggle
    mov     x3, x23
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// Borrow x0 check item and x1 bar. Apply the current state on activation.
// Void return, AAPCS64 volatile state changes.
    .type   toggle, %function
toggle:
    stp     x1, x30, [sp, #-16]!
    bl      gtk_check_menu_item_get_active
    cmp     w0, #0
    ldp     x0, x30, [sp], #16
    b.eq    .Lhide
    b       gtk_widget_show
.Lhide:
    b       gtk_widget_hide
    .size   toggle, .-toggle


    .section .note.GNU-stack,"",%progbits
