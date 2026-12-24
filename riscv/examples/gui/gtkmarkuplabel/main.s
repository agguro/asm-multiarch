# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Center multiline Pango markup in a GtkLabel.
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
    .asciz  "GtkMarkupLabel"
.Ldestroy:
    .asciz  "destroy"

.Lmarkup:
    .ascii  "Cold was my soul\n"
    .ascii  "Untold was the pain\n"
    .ascii  "I faced when you left me\n"
    .ascii  "A rose in the rain....\n"
    .ascii  "So I swore to the razor\n"
    .ascii  "That never, enchained\n"
    .ascii  "Would your dark nails of faith\n"
    .ascii  "<i>Be pushed through my veins again</i>\n"
    .ascii  "\n"
    .ascii  "Bared on your tomb\n"
    .ascii  "<b>I&#39;m a prayer for your loneliness</b>\n"
    .ascii  "And would you ever soon\n"
    .ascii  "Come above onto me?\n"
    .ascii  "<u>For once upon a time</u>\n"
    .ascii  "On the binds of your lowliness\n"
    .asciz  "<b><i><u>I could always find the slot for your sacred key</u></i></b>"

    .equ    GTK_JUSTIFY_CENTER, 2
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

# Start with an empty label. Parse markup before GTK measures each line.
    mv      a0, zero
    call    gtk_label_new
    mv      s2, a0
    lla     a1, .Lmarkup
    call    gtk_label_set_markup
    mv      a0, s2
    li      a1, GTK_JUSTIFY_CENTER
    call    gtk_label_set_justify
    mv      a0, s1
    mv      a1, s2
    call    gtk_container_add
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
