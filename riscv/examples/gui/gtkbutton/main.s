# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Display a Quit button and a memory-loaded PNG icon.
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
    .asciz  "GtkButton"
.Ldestroy:
    .asciz  "destroy"

.Lcaption:
    .asciz  "Quit"
.Lclicked:
    .asciz  "clicked"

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
    lla     a0, .Lcaption
    call    gtk_button_new_with_label
    mv      s3, a0
    li      a1, 80
    li      a2, 35
    call    gtk_widget_set_size_request

# G_CONNECT_SWAPPED makes the window the first argument of destroy.
# Both Quit and the window manager then trigger the same loop exit.
    mv      a0, s3
    lla     a1, .Lclicked
    la      a2, gtk_widget_destroy
    mv      a3, s1
    mv      a4, zero
    li      a5, 2
    call    g_signal_connect_data
    mv      a0, s2
    mv      a1, s3
    li      a2, 50
    li      a3, 50
    call    gtk_fixed_put
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
