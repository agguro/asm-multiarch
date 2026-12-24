# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Use GTK stock image items, a mnemonic and Ctrl+Q.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
# Linux initial stack supplies arguments. s1 retains the window until
# destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, @function
_start:
    gtk_menu_window gtk_menu_item_new_with_mnemonic
    call    gtk_accel_group_new
    mv      s4, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_window_add_accel_group

# Append the requested GTK stock item to s3 and retain it in s5.
# The group in s4 supplies the associated keyboard shortcuts.
    .macro  stock_item id
    lla     a0, \id
    mv      a1, s4
    call    gtk_image_menu_item_new_from_stock
    mv      s5, a0
    mv      a1, a0
    mv      a0, s3
    call    gtk_menu_shell_append
    .endm
    stock_item .Lnew
    stock_item .Lopen
    call    gtk_separator_menu_item_new
    mv      a1, a0
    mv      a0, s3
    call    gtk_menu_shell_append
    stock_item .Lquit

    mv      a0, s5
    lla     a1, .Lactivate
    mv      a2, s4
    li      a3, GDK_KEY_Q_LOWER
    li      a4, GDK_CONTROL_MASK
    li      a5, GTK_ACCEL_VISIBLE
    call    gtk_widget_add_accelerator
    mv      a0, s4                  # The window retains the group
    call    g_object_unref

# Both the Quit item and window destruction end the same main loop.
    mv      a0, s5
    lla     a1, .Lactivate
    la      a2, gtk_main_quit
    mv      a3, zero
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
