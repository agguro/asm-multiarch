# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Center multiline Pango markup in a GtkLabel.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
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

# Function:     _start
# Input:        Linux initial stack, with argc followed by the argv vector.
# Output:       Exit 0 after window destruction or 1 if GTK cannot initialize.
# Clobbers:     Process registers and flags. No return. GTK owns the window
#               until destroy. Keep its pointer in callee-saved r12.
    .global _start
    .type   _start, @function
_start:
    gtk_start
    movl    $GTK_WINDOW_TOPLEVEL, %edi
    call    gtk_window_new@PLT
    movq    %rax, %r12
    movq    %rax, %rdi
    leaq    .Ltitle(%rip), %rsi
    call    gtk_window_set_title@PLT

    # Both requests must precede the first mapping of the window.
    movq    %r12, %rdi
    movl    $WIDTH, %esi
    movl    $HEIGHT, %edx
    call    gtk_window_set_default_size@PLT
    movq    %r12, %rdi
    movl    $GTK_WIN_POS_CENTER, %esi
    call    gtk_window_set_position@PLT

    gtk_set_logo

    # Start with an empty label. The markup setter parses the nested
    # spans and character reference before GTK measures each line.
    xorl    %edi, %edi
    call    gtk_label_new@PLT
    movq    %rax, %r13
    movq    %rax, %rdi
    leaq    .Lmarkup(%rip), %rsi
    call    gtk_label_set_markup@PLT
    movq    %r13, %rdi
    movl    $GTK_JUSTIFY_CENTER, %esi
    call    gtk_label_set_justify@PLT
    movq    %r12, %rdi
    movq    %r13, %rsi
    call    gtk_container_add@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
