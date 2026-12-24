# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Show or hide a status bar from a View menu check item.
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
    .asciz  "menu"
.Ldestroy:
    .asciz  "destroy"

.Lactivate:
    .asciz  "activate"
.Lmenu_label:
    .asciz  "View"
.Lcaption:
    .asciz  "View statusbar"
    .equ    GTK_ORIENTATION_VERTICAL, 1
.Lpath:
    .asciz  "../gtk3/resources/pictures/logo.png"

    .section .text

# Function:     _start
# Input:        Linux initial stack, with argc followed by the argv vector.
# Output:       Exit 0 after window destruction or 1 if GTK cannot initialize.
# Clobbers:     Process registers and flags. No return. GTK owns the window
#               until destroy. Keep its pointer in callee-saved r12.
    .global _start
    .type   _start, @function
_start:
    gtk_menu_window

    # Match the initial check mark to the visibility from show_all.
    leaq    .Lcaption(%rip), %rdi
    call    gtk_check_menu_item_new_with_label@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    movl    $1, %esi
    call    gtk_check_menu_item_set_active@PLT
    movq    %r14, %rdi
    movq    %rbx, %rsi
    call    gtk_menu_shell_append@PLT

    call    gtk_statusbar_new@PLT
    movq    %rax, %r15
    movq    %rax, %rdi
    xorl    %esi, %esi                  # Single message in context zero
    leaq    .Lcaption(%rip), %rdx
    call    gtk_statusbar_push@PLT
    movq    %r13, %rdi
    movq    %r15, %rsi
    xorl    %edx, %edx
    xorl    %ecx, %ecx
    movl    $1, %r8d
    call    gtk_box_pack_end@PLT
    movq    %rbx, %rdi
    leaq    .Lactivate(%rip), %rsi
    leaq    .Ltoggle(%rip), %rdx
    movq    %r15, %rcx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Ltoggle
# Input:        rdi = activated check item, rsi = status bar.
# Output:       Apply the current check state to the status bar.
# Clobbers:     Volatile registers and flags.
    .type   .Ltoggle, @function
.Ltoggle:
    pushq   %rsi
    call    gtk_check_menu_item_get_active@PLT
    popq    %rdi
    testl   %eax, %eax
    jz      .Lhide
    jmp     gtk_widget_show@PLT
.Lhide:
    jmp     gtk_widget_hide@PLT
    .size   .Ltoggle, .-.Ltoggle

    .section .note.GNU-stack,"",@progbits
