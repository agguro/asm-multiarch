# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Apply a selected foreground color to a sample label.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 500
    .equ    HEIGHT, 200
    .section .rodata
.Ltitle:
    .asciz  "Color Selection Dialog"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Ltool:
    .asciz  "gtk-select-color"
.Ltext:
    .asciz  "This is the demonstration text"
.Ldialog:
    .asciz  "Select Color"
    .equ    GTK_ORIENTATION_VERTICAL, 1
    .equ    GTK_TOOLBAR_ICONS, 0
    .equ    GTK_JUSTIFY_CENTER, 2
    .equ    GTK_RESPONSE_OK, -5
    .equ    GTK_STATE_NORMAL, 0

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

    movl    $GTK_ORIENTATION_VERTICAL, %edi
    xorl    %esi, %esi
    call    gtk_box_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT
    call    gtk_toolbar_new@PLT
    movq    %rax, %r14
    movq    %rax, %rdi
    movl    $GTK_TOOLBAR_ICONS, %esi
    call    gtk_toolbar_set_style@PLT
    leaq    .Ltool(%rip), %rdi
    call    gtk_tool_button_new_from_stock@PLT
    movq    %rax, %r15
    movq    %r14, %rdi
    movq    %rax, %rsi
    movl    $-1, %edx
    call    gtk_toolbar_insert@PLT
    movq    %r13, %rdi
    movq    %r14, %rsi
    xorl    %edx, %edx
    xorl    %ecx, %ecx
    movl    $5, %r8d
    call    gtk_box_pack_start@PLT

    # Give the sample the remaining space without stretching its text.
    leaq    .Ltext(%rip), %rdi
    call    gtk_label_new@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    movl    $GTK_JUSTIFY_CENTER, %esi
    call    gtk_label_set_justify@PLT
    movq    %r13, %rdi
    movq    %rbx, %rsi
    movl    $1, %edx
    xorl    %ecx, %ecx
    movl    $5, %r8d
    call    gtk_box_pack_start@PLT
    movq    %r15, %rdi
    leaq    .Lclicked(%rip), %rsi
    leaq    .Lselect(%rip), %rdx
    movq    %rbx, %rcx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Lselect
# Input:        rdi = toolbar button, rsi = sample label.
# Output:       Apply the chosen foreground only on OK.
# Clobbers:     Volatile registers and flags.
    .type   .Lselect, @function
.Lselect:
    pushq   %rbx
    pushq   %r12
    pushq   %r13
    subq    $16, %rsp                   # GdkColor and alignment padding
    movq    %rsi, %r12
    call    gtk_widget_get_toplevel@PLT
    movq    %rax, %r13
    leaq    .Ldialog(%rip), %rdi
    call    gtk_color_selection_dialog_new@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    movq    %r13, %rsi
    call    gtk_window_set_transient_for@PLT
    movq    %rbx, %rdi
    call    gtk_dialog_run@PLT
    cmpl    $GTK_RESPONSE_OK, %eax
    jne     .Ldismiss
    movq    %rbx, %rdi
    call    gtk_color_selection_dialog_get_color_selection@PLT
    movq    %rax, %rdi
    movq    %rsp, %rsi
    call    gtk_color_selection_get_current_color@PLT
    movq    %r12, %rdi
    movl    $GTK_STATE_NORMAL, %esi
    movq    %rsp, %rdx
    call    gtk_widget_modify_fg@PLT
.Ldismiss:
    movq    %rbx, %rdi
    call    gtk_widget_destroy@PLT
    addq    $16, %rsp
    popq    %r13
    popq    %r12
    popq    %rbx
    ret
    .size   .Lselect, .-.Lselect

    .section .note.GNU-stack,"",@progbits
