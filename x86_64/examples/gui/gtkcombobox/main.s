# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Display the active combo box selection in a label.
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
    .asciz  "GtkComboBox"
.Ldestroy:
    .asciz  "destroy"

.Lcaption:
    .asciz  "here comes your choice"
.Lchanged:
    .asciz  "changed"
.Lubuntu:
    .asciz  "Ubuntu"
.Lmandriva:
    .asciz  "Mandriva"
.Lfedora:
    .asciz  "Fedora"
.Lmint:
    .asciz  "Mint"
.Lgentoo:
    .asciz  "Gentoo"
.Ldebian:
    .asciz  "Debian"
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

    # Keep the container and selector in r13 and r14 across GTK calls.
    call    gtk_fixed_new@PLT
    movq    %rax, %r13
    call    gtk_combo_box_text_new@PLT
    movq    %rax, %r14
    .irp    name, .Lubuntu, .Lmandriva, .Lfedora, .Lmint, .Lgentoo, .Ldebian
    movq    %r14, %rdi
    leaq    \name(%rip), %rsi
    call    gtk_combo_box_text_append_text@PLT
    .endr

    movq    %r13, %rdi
    movq    %r14, %rsi
    movl    $50, %edx
    movl    $50, %ecx
    call    gtk_fixed_put@PLT
    movq    %r12, %rdi
    movq    %r13, %rsi
    call    gtk_container_add@PLT

    leaq    .Lcaption(%rip), %rdi
    call    gtk_label_new@PLT
    movq    %rax, %r15
    movq    %r13, %rdi
    movq    %rax, %rsi
    movl    $50, %edx
    movl    $110, %ecx                  # Result label below the selector
    call    gtk_fixed_put@PLT

    movq    %r14, %rdi
    leaq    .Lchanged(%rip), %rsi
    leaq    combo_select(%rip), %rdx
    movq    %r15, %rcx                  # The container owns the label
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     combo_select
# Input:        Borrowed GtkComboBoxText in rdi and GtkLabel in rsi.
# Output:       Copy the current selection to the label. With no selection
#               leave the previous text intact. Void return.
# Clobbers:     SysV volatile registers and flags.
    .type   combo_select, @function
combo_select:
    pushq   %rbx                        # Retain label and align nested calls
    movq    %rsi, %rbx
    call    gtk_combo_box_text_get_active_text@PLT
    testq   %rax, %rax
    jz      .Ldone
    movq    %rbx, %rdi
    movq    %rax, %rbx                  # This getter returns an owned string
    movq    %rax, %rsi
    call    gtk_label_set_text@PLT
    movq    %rbx, %rdi
    call    g_free@PLT
.Ldone:
    popq    %rbx
    ret
    .size   combo_select, .-combo_select

    .section .note.GNU-stack,"",@progbits
