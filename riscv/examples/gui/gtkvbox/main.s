# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Use a vertical GtkBox and a common title callback.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
    mv      a0, s1
    li      a1, 5
    call    gtk_container_set_border_width
    li      a0, 1                   # Vertical orientation
    li      a1, 1
    call    gtk_box_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add

# Divide extra space evenly. Each button borrows the same parent window
# as its signal context and supplies its own caption at click time.
    .irp    label, .Lsettings, .Laccounts, .Lloans, .Lcash, .Ldebts
    lla     a0, \label
    call    gtk_button_new_with_label
    mv      s3, a0
    mv      a1, a0
    mv      a0, s2
    li      a2, 1
    li      a3, 1
    mv      a4, zero
    call    gtk_box_pack_start
    mv      a0, s3
    lla     a1, .Lclicked
    lla     a2, on_button_clicked
    mv      a3, s1
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    .endr
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# a0 clicked button, a1 parent. Use the borrowed label immediately.
# Void return, LP64D volatile state changes.
    .type   on_button_clicked, @function
on_button_clicked:
    addi    sp, sp, -16
    sd      a1, 0(sp)
    sd      ra, 8(sp)
    call    gtk_button_get_label
    mv      a1, a0
    ld      a0, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    tail    gtk_window_set_title
    .size   on_button_clicked, .-on_button_clicked


    .section .note.GNU-stack,"",@progbits
