# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Print a line for every activation of a GTK button.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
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

    call    gtk_fixed_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT

    leaq    .Lbutton(%rip), %rdi
    call    gtk_button_new_with_label@PLT
    movq    %rax, %r14
    movq    %r13, %rdi
    movq    %r14, %rsi
    movl    $50, %edx
    movl    $50, %ecx
    call    gtk_fixed_put@PLT
    movq    %r14, %rdi
    movl    $80, %esi
    movl    $35, %edx
    call    gtk_widget_set_size_request@PLT

    # No user data, closure cleanup or special connection flags.
    movq    %r14, %rdi
    leaq    .Lclicked(%rip), %rsi
    leaq    .Lprint(%rip), %rdx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Lprint
# Input:        Clicked button and user data, both unused.
# Output:       Print one line on standard output.
# Clobbers:     Volatile registers and flags.
    .type   .Lprint, @function
.Lprint:
    leaq    .Lmessage(%rip), %rdi
    xorl    %eax, %eax                  # No vector arguments to g_print
    jmp     g_print@PLT
    .size   .Lprint, .-.Lprint

    .section .note.GNU-stack,"",@progbits
