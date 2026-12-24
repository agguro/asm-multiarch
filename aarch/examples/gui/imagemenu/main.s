// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Use GTK stock image items, a mnemonic and Ctrl+Q.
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
    .asciz  "_File"
.Lnew:
    .asciz  "gtk-new"
.Lopen:
    .asciz  "gtk-open"
.Lquit:
    .asciz  "gtk-quit"
    .equ    GDK_KEY_Q_LOWER, 0x71
    .equ    GDK_CONTROL_MASK, 4
    .equ    GTK_ACCEL_VISIBLE, 1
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
    gtk_menu_window gtk_menu_item_new_with_mnemonic
    bl      gtk_accel_group_new
    mov     x22, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_window_add_accel_group

// Append the requested GTK stock item to x21 and retain it in x23.
// The group in x22 supplies the associated keyboard shortcuts.
    .macro  stock_item id
    adr     x0, \id
    mov     x1, x22
    bl      gtk_image_menu_item_new_from_stock
    mov     x23, x0
    mov     x1, x0
    mov     x0, x21
    bl      gtk_menu_shell_append
    .endm
    stock_item .Lnew
    stock_item .Lopen
    bl      gtk_separator_menu_item_new
    mov     x1, x0
    mov     x0, x21
    bl      gtk_menu_shell_append
    stock_item .Lquit

    mov     x0, x23
    adr     x1, .Lactivate
    mov     x2, x22
    mov     w3, #GDK_KEY_Q_LOWER
    mov     w4, #GDK_CONTROL_MASK
    mov     w5, #GTK_ACCEL_VISIBLE
    bl      gtk_widget_add_accelerator
    mov     x0, x22                 // The window retains the group
    bl      g_object_unref

// Both the Quit item and window destruction end the same main loop.
    mov     x0, x23
    adr     x1, .Lactivate
    adrp    x2, :got:gtk_main_quit
    ldr     x2, [x2, :got_lo12:gtk_main_quit]
    mov     x3, xzr
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
