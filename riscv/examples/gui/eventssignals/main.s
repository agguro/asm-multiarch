# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Print a line for every activation of a GTK button.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 230
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "GtkButton"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lbutton:
    .asciz  "Click"
.Lmessage:
    .asciz  "Clicked\n"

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
    call    gtk_fixed_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add
    lla     a0, .Lbutton
    call    gtk_button_new_with_label
    mv      s3, a0
    li      a1, 80
    li      a2, 35
    call    gtk_widget_set_size_request
    mv      a0, s2
    mv      a1, s3
    li      a2, 50
    li      a3, 50
    call    gtk_fixed_put
    mv      a0, s3
    lla     a1, .Lclicked
    lla     a2, report
    mv      a3, zero
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# The clicked callback ignores its button and context. Tail-call GLib
# to print one line. Void return, volatile registers may change.
    .type   report, @function
report:
    lla     a0, .Lmessage
    tail    g_print
    .size   report, .-report


    .section .note.GNU-stack,"",@progbits
