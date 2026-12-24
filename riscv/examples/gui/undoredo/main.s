# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Change Undo and Redo sensitivity at the counter limits.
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
    .asciz  "Undo/Redo Toolbar"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lundo:
    .asciz  "gtk-undo"
.Lundo_name:
    .asciz  "undo"
.Lredo:
    .asciz  "gtk-redo"
.Lredo_name:
    .asciz  "redo"
.Lquit:
    .asciz  "gtk-quit"
    .equ    GTK_TOOLBAR_ICONS, 0
    .equ    GTK_ORIENTATION_VERTICAL, 1
.Lpath:
    .asciz  "../gtk3/resources/pictures/logo.png"

    .section .data
    .balign 4
.Lcount:
    .long   2
    .equ    LIMIT, 5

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
    add_tool .Lundo, .Lundo_name
    mv      s4, s5
    add_tool .Lredo, .Lredo_name

# Pass the opposite button as the context of each clicked signal.
    mv      a0, s4
    mv      a3, s5
    call    connect_tool
    mv      a0, s5
    mv      a3, s4
    call    connect_tool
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

# Private helper. Connect button a0 with peer a3. Return handler ID
# in a0. LP64D volatile state changes.
    .type   connect_tool, @function
connect_tool:
    lla     a1, .Lclicked
    lla     a2, change
    mv      a4, zero
    mv      a5, zero
    tail    g_signal_connect_data
    .size   connect_tool, .-connect_tool

    .section .text.change,"ax",@progbits
    .p2align 2
# Borrow clicked button a0 and peer a1. The UI only dispatches active
# buttons. Normalize s1 to Undo and s2 to Redo before setting both
# sensitivities. Void return, LP64D volatile state changes.
    .type   change, @function
change:
    addi    sp, sp, -32
    sd      s1, 0(sp)
    sd      s2, 8(sp)
    sd      s3, 16(sp)
    sd      ra, 24(sp)
    mv      s1, a0
    mv      s2, a1
    call    gtk_widget_get_name
    lla     a1, .Lundo_name
    call    strcmp
    lla     a2, .Lcount
    lw      s3, 0(a2)
    beqz    a0, .Lundo_step
    mv      a3, s1
    mv      s1, s2
    mv      s2, a3
    addi    s3, s3, 1
    j       .Lupdate
.Lundo_step:
    addi    s3, s3, -1
.Lupdate:
    sw      s3, 0(a2)
    mv      a0, s1
    sgtz    a1, s3
    call    gtk_widget_set_sensitive
    mv      a0, s2
    li      t6, LIMIT
    slt     a1, s3, t6
    call    gtk_widget_set_sensitive
    ld      s3, 16(sp)
    ld      ra, 24(sp)
    ld      s1, 0(sp)
    ld      s2, 8(sp)
    addi    sp, sp, 32
    ret
    .size   change, .-change


    .section .note.GNU-stack,"",@progbits
