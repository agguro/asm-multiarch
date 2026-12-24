# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Arrange stock tool buttons on an icon-only GTK toolbar.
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
    .asciz  "toolbar"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lnew:
    .asciz  "gtk-new"
.Lopen:
    .asciz  "gtk-open"
.Lsave:
    .asciz  "gtk-save"
.Lquit:
    .asciz  "gtk-quit"
    .equ    GTK_TOOLBAR_ICONS, 0
    .equ    GTK_ORIENTATION_VERTICAL, 1
.Lpath:
    .asciz  "../gtk3/resources/pictures/logo.png"

    .section .text

# Macro:        add_tool
# Input:        Stock ID label and r14 = toolbar.
# Output:       Append a button and retain its address in rbx.
# Clobbers:     Volatile registers and flags.
    .macro add_tool id
    leaq    \id(%rip), %rdi
    call    gtk_tool_button_new_from_stock@PLT
    movq    %rax, %rbx
    movq    %r14, %rdi
    movq    %rax, %rsi
    movl    $-1, %edx                   # Append after existing tools
    call    gtk_toolbar_insert@PLT
    .endm

# Function:     _start
# Input:        Linux initial stack, with argc followed by the argv vector.
# Output:       Exit 0 on either exit path or 1 if GTK cannot initialize.
# Clobbers:     Process registers and flags. No return. GTK owns the window
#               until destroy. Keep its pointer in callee-saved r12.
    .global _start
    .type   _start, @function
_start:
    gtk_box_window
    call    gtk_toolbar_new@PLT
    movq    %rax, %r14
    movq    %rax, %rdi
    movl    $GTK_TOOLBAR_ICONS, %esi
    call    gtk_toolbar_set_style@PLT
    movq    %r14, %rdi
    movl    $2, %esi
    call    gtk_container_set_border_width@PLT

    add_tool .Lnew
    add_tool .Lopen
    add_tool .Lsave
    call    gtk_separator_tool_item_new@PLT
    movq    %r14, %rdi
    movq    %rax, %rsi
    movl    $-1, %edx
    call    gtk_toolbar_insert@PLT
    add_tool .Lquit

    movq    %r13, %rdi
    movq    %r14, %rsi
    xorl    %edx, %edx
    xorl    %ecx, %ecx
    movl    $5, %r8d
    call    gtk_box_pack_start@PLT

    # Both clicked and destroy end this program's only main loop.
    movq    %rbx, %rdi
    leaq    .Lclicked(%rip), %rsi
    movq    gtk_main_quit@GOTPCREL(%rip), %rdx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
