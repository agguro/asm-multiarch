# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Derived From: ZetCode GTK3 Examples
# Description:  Pass Linux startup arguments to GTK 3 and center a 230 by 150 window.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 230
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "A centered window"
.Ldestroy:
    .asciz  "destroy"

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
    gtk_run_window
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
