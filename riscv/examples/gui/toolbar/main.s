# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Arrange stock tool buttons on an icon-only GTK toolbar.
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
    .asciz  "toolbar"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lnew:
    .asciz  "gtk-new"
.Lopen:
    .asciz  "gtk-open"
.Lsave:
    .asciz  "gtk-save"
.Lquit:
    .asciz  "gtk-quit"
    .equ    GTK_TOOLBAR_ICONS, 0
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
    gtk_box_window
    call    gtk_toolbar_new
    mv      s3, a0
    li      a1, GTK_TOOLBAR_ICONS
    call    gtk_toolbar_set_style
    mv      a0, s3
    li      a1, 2
    call    gtk_container_set_border_width

# Insert at the end of toolbar s3. Retain the new button in s5.
# An optional widget name distinguishes actions in a common callback.
    .macro  add_tool id, name
    lla     a0, \id
    call    gtk_tool_button_new_from_stock
    mv      s5, a0
    .ifnb   \name
    lla     a1, \name
    call    gtk_widget_set_name
    .endif
    mv      a0, s3
    mv      a1, s5
    li      a2, -1
    call    gtk_toolbar_insert
    .endm
    add_tool .Lnew
    add_tool .Lopen
    add_tool .Lsave
    call    gtk_separator_tool_item_new
    mv      a1, a0
    mv      a0, s3
    li      a2, -1
    call    gtk_toolbar_insert
    add_tool .Lquit
    mv      a0, s2
    mv      a1, s3
    mv      a2, zero
    mv      a3, zero
    li      a4, 5
    call    gtk_box_pack_start

# Both the Quit item and window destruction end the same main loop.
    mv      a0, s5
    lla     a1, .Lclicked
    la      a2, gtk_main_quit
    mv      a3, zero
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
