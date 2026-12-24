# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Toggle a window title with an initially active check button.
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
    .asciz  "GtkCheckButton"
.Ldestroy:
    .asciz  "destroy"

.Lcaption:
    .asciz  "Show title"
.Lempty:
    .asciz  ""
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
    call    gtk_check_button_new_with_label
    mv      s3, a0
    li      a1, 1
    call    gtk_toggle_button_set_active
    mv      a0, s3
    li      a1, 1
    call    gtk_widget_set_can_focus

# Start with a visible title before installing the click handler.
    mv      a0, s3
    lla     a1, .Lclicked
    lla     a2, toggle_title
    mv      a3, s1
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    mv      a0, s2
    mv      a1, s3
    li      a2, 50
    li      a3, 50
    call    gtk_fixed_put
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Borrow the check button in a0 and its parent in a1. Tail-call the
# title setter. Void return, LP64D volatile state changes.
    .type   toggle_title, @function
toggle_title:
    addi    sp, sp, -16
    sd      a1, 0(sp)
    sd      ra, 8(sp)
    call    gtk_toggle_button_get_active
    mv      t0, a0
    ld      a0, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    lla     a1, .Ltitle
    bnez    t0, .Lset
    lla     a1, .Lempty
.Lset:
    tail    gtk_window_set_title
    .size   toggle_title, .-toggle_title


    .section .note.GNU-stack,"",@progbits
