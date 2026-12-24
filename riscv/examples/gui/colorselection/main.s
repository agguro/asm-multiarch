# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Apply a selected foreground color to a sample label.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 500
    .equ    HEIGHT, 200
    .section .rodata
.Ltitle:
    .asciz  "Color Selection Dialog"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Ltool:
    .asciz  "gtk-select-color"
.Ltext:
    .asciz  "This is the demonstration text"
.Ldialog:
    .asciz  "Select Color"
    .equ    GTK_ORIENTATION_VERTICAL, 1
    .equ    GTK_TOOLBAR_ICONS, 0
    .equ    GTK_JUSTIFY_CENTER, 2
    .equ    GTK_RESPONSE_OK, -5
    .equ    GTK_STATE_NORMAL, 0

    .section .text

    .p2align 2
# Linux initial stack supplies arguments. s1 retains the window until
# destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, @function
_start:
    gtk_start
    li      a0, GTK_WINDOW_TOPLEVEL
    call    gtk_window_new
    mv      s1, a0
    mv      a0, s1
    lla     a1, .Ltitle
    call    gtk_window_set_title
    mv      a0, s1
    li      a1, WIDTH
    li      a2, HEIGHT
    call    gtk_window_set_default_size
    mv      a0, s1
    li      a1, GTK_WIN_POS_CENTER
    call    gtk_window_set_position

    li      a0, GTK_ORIENTATION_VERTICAL
    mv      a1, zero
    call    gtk_box_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add
    call    gtk_toolbar_new
    mv      s3, a0
    li      a1, GTK_TOOLBAR_ICONS
    call    gtk_toolbar_set_style
    lla     a0, .Ltool
    call    gtk_tool_button_new_from_stock
    mv      s4, a0
    mv      a1, a0
    mv      a0, s3
    li      a2, -1
    call    gtk_toolbar_insert
    mv      a0, s2
    mv      a1, s3
    mv      a2, zero
    mv      a3, zero
    li      a4, 5
    call    gtk_box_pack_start

# Expand the sample into remaining space without stretching its text.
    lla     a0, .Ltext
    call    gtk_label_new
    mv      s5, a0
    li      a1, GTK_JUSTIFY_CENTER
    call    gtk_label_set_justify
    mv      a0, s2
    mv      a1, s5
    li      a2, 1
    mv      a3, zero
    li      a4, 5
    call    gtk_box_pack_start
    mv      a0, s4
    lla     a1, .Lclicked
    lla     a2, select_value
    mv      a3, s5
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Click callback a0 button, a1 borrowed label. Apply only on OK.
# The last 16 stack bytes hold GdkColor and padding. Void return,
# LP64D volatile state changes. Destroy the dialog on all responses.
    .type   select_value, @function
select_value:
    addi    sp, sp, -48
    sd      s1, 0(sp)
    sd      s2, 8(sp)
    sd      s3, 16(sp)
    sd      ra, 24(sp)
    mv      s1, a1
    call    gtk_widget_get_toplevel
    mv      s2, a0
    lla     a0, .Ldialog
    call    gtk_color_selection_dialog_new
    mv      s3, a0
    mv      a1, s2
    call    gtk_window_set_transient_for
    mv      a0, s3
    call    gtk_dialog_run
    li      t6, GTK_RESPONSE_OK
    bne     a0, t6, .Ldismiss
    mv      a0, s3
    call    gtk_color_selection_dialog_get_color_selection
    addi    a1, sp, 32
    call    gtk_color_selection_get_current_color
    mv      a0, s1
    li      a1, GTK_STATE_NORMAL
    addi    a2, sp, 32
    call    gtk_widget_modify_fg
.Ldismiss:
    mv      a0, s3
    call    gtk_widget_destroy
    ld      s3, 16(sp)
    ld      ra, 24(sp)
    ld      s1, 0(sp)
    ld      s2, 8(sp)
    addi    sp, sp, 48
    ret
    .size   select_value, .-select_value


    .section .note.GNU-stack,"",@progbits
