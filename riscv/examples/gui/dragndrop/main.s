# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Drag an undecorated window with the left mouse button.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 230
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "Drag and Drop"
.Ldestroy:
    .asciz  "destroy"

.Lpress:
    .asciz  "button-press-event"

    .equ    GDK_BUTTON_PRESS_MASK, 1 << 8
    .include "drag.inc"
# Linux entry, forward arguments to GTK. The blank undecorated client
# receives button presses. Close normally with status 0, init failure 1.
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
    call    gtk_grid_new
    mv      a1, a0
    mv      a0, s1
    call    gtk_window_set_titlebar
    mv      a0, s1
    mv      a1, zero
    call    gtk_window_set_decorated
    mv      a0, s1
    li      a1, GDK_BUTTON_PRESS_MASK
    call    gtk_widget_add_events
    mv      a0, s1
    lla     a1, .Lpress
    lla     a2, drag
    mv      a3, zero
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
