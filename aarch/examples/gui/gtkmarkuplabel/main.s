// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Center multiline Pango markup in a GtkLabel.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
// Linux initial stack supplies arguments. x19 retains the window until
// destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, %function
_start:
    gtk_start
    mov     w0, #GTK_WINDOW_TOPLEVEL
    bl      gtk_window_new
    mov     x19, x0
    mov     x0, x19
    adr     x1, .Ltitle
    bl      gtk_window_set_title
    mov     x0, x19
    mov     w1, #WIDTH
    mov     w2, #HEIGHT
    bl      gtk_window_set_default_size
    mov     x0, x19
    mov     w1, #GTK_WIN_POS_CENTER
    bl      gtk_window_set_position
    gtk_set_logo

// Start with an empty label. Parse markup before GTK measures each line.
    mov     x0, xzr
    bl      gtk_label_new
    mov     x20, x0
    adr     x1, .Lmarkup
    bl      gtk_label_set_markup
    mov     x0, x20
    mov     w1, #GTK_JUSTIFY_CENTER
    bl      gtk_label_set_justify
    mov     x0, x19
    mov     x1, x20
    bl      gtk_container_add
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
