# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Show or hide a status bar from a View menu check item.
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
    .asciz  "View"
.Lcaption:
    .asciz  "View statusbar"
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
    gtk_menu_window
# The initial check mark agrees with show_all before signal connection.
    lla     a0, .Lcaption
    call    gtk_check_menu_item_new_with_label
    mv      s4, a0
    li      a1, 1
    call    gtk_check_menu_item_set_active
    mv      a0, s3
    mv      a1, s4
    call    gtk_menu_shell_append
    call    gtk_statusbar_new
    mv      s5, a0
    mv      a1, zero
    lla     a2, .Lcaption
    call    gtk_statusbar_push
    mv      a0, s2
    mv      a1, s5
    mv      a2, zero
    mv      a3, zero
    li      a4, 1
    call    gtk_box_pack_end
    mv      a0, s4
    lla     a1, .Lactivate
    lla     a2, toggle
    mv      a3, s5
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Borrow a0 check item and a1 bar. Apply the current state on activation.
# Void return, LP64D volatile state changes.
    .type   toggle, @function
toggle:
    addi    sp, sp, -16
    sd      a1, 0(sp)
    sd      ra, 8(sp)
    call    gtk_check_menu_item_get_active
    ld      a0, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    beq     a0, zero, .Lhide
    tail    gtk_widget_show
.Lhide:
    tail    gtk_widget_hide
    .size   toggle, .-toggle


    .section .note.GNU-stack,"",@progbits
