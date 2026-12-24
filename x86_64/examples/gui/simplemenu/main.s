# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  End the GTK main loop from File > Quit or window close.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_menu.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 250
    .equ    HEIGHT, 200
    .section .rodata
.Ltitle:
    .asciz  "simple menu"
.Ldestroy:
    .asciz  "destroy"

.Lactivate:
    .asciz  "activate"
.Lmenu_label:
    .asciz  "File"
.Lcaption:
    .asciz  "Quit"
    .equ    GTK_ORIENTATION_VERTICAL, 1
.Lpath:
    .asciz  "../gtk3/resources/pictures/logo.png"

    .section .text

# Function:     _start
# Input:        Linux initial stack, with argc followed by the argv vector.
# Output:       Exit 0 on either exit path or 1 if GTK cannot initialize.
# Clobbers:     Process registers and flags. No return. GTK owns the window
#               until destroy. Keep its pointer in callee-saved r12.
    .global _start
    .type   _start, @function
_start:
    gtk_menu_window

    leaq    .Lcaption(%rip), %rdi
    call    gtk_menu_item_new_with_label@PLT
    movq    %rax, %rbx
    movq    %r14, %rdi
    movq    %rax, %rsi
    call    gtk_menu_shell_append@PLT

    # Both activate and destroy end this program's only main loop.
    movq    %rbx, %rdi
    leaq    .Lactivate(%rip), %rsi
    movq    gtk_main_quit@GOTPCREL(%rip), %rdx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
