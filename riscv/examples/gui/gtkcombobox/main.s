# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Display the active combo box selection in a label.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
    gtk_set_logo
    call    gtk_fixed_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add
    call    gtk_combo_box_text_new
    mv      s3, a0
    .irp    name, .Lubuntu, .Lmandriva, .Lfedora, .Lmint, .Lgentoo, .Ldebian
    mv      a0, s3
    lla     a1, \name
    call    gtk_combo_box_text_append_text
    .endr
    mv      a0, s2
    mv      a1, s3
    li      a2, 50
    li      a3, 50
    call    gtk_fixed_put

# The fixed container owns the selector and its result label.
    lla     a0, .Lcaption
    call    gtk_label_new
    mv      s4, a0
    mv      a1, a0
    mv      a0, s2
    li      a2, 50
    li      a3, 110
    call    gtk_fixed_put
    mv      a0, s3
    lla     a1, .Lchanged
    lla     a2, combo_select
    mv      a3, s4
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Borrow selector a0 and label a1. The getter returns owned text or NULL.
# The label copies the string before g_free. Void, volatile state changes.
    .type   combo_select, @function
combo_select:
    addi    sp, sp, -16
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    mv      s1, a1
    call    gtk_combo_box_text_get_active_text
    beqz    a0, .Ldone
    mv      a1, a0
    mv      a0, s1
    mv      s1, a1
    call    gtk_label_set_text
    mv      a0, s1
    call    g_free
.Ldone:
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   combo_select, .-combo_select


    .section .note.GNU-stack,"",@progbits
