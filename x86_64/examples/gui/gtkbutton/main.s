# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Display a Quit button and a memory-loaded PNG icon.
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
    .asciz  "GtkButton"
.Ldestroy:
    .asciz  "destroy"

.Lcaption:
    .asciz  "Quit"
.Lclicked:
    .asciz  "clicked"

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

    # The window owns the fixed container, which in turn owns the button.
    call    gtk_fixed_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT
    leaq    .Lcaption(%rip), %rdi
    call    gtk_button_new_with_label@PLT
    movq    %rax, %r14
    movq    %rax, %rdi
    movl    $80, %esi                   # Original 80 by 35 pixel request
    movl    $35, %edx
    call    gtk_widget_set_size_request@PLT

    # Destroy the window on click so the same destroy handler ends the
    # loop for both Quit and WM_DELETE_WINDOW. Swap in the window argument.
    movq    %r14, %rdi
    leaq    .Lclicked(%rip), %rsi
    movq    gtk_widget_destroy@GOTPCREL(%rip), %rdx
    movq    %r12, %rcx
    xorl    %r8d, %r8d
    movl    $2, %r9d                    # G_CONNECT_SWAPPED
    call    g_signal_connect_data@PLT
    movq    %r13, %rdi
    movq    %r14, %rsi
    movl    $50, %edx                   # Place the button at (50, 50)
    movl    $50, %ecx
    call    gtk_fixed_put@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
