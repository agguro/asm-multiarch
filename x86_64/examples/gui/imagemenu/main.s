# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Use GTK stock image items, a mnemonic and Ctrl+Q.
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
    .asciz  "_File"
.Lnew:
    .asciz  "gtk-new"
.Lopen:
    .asciz  "gtk-open"
.Lquit:
    .asciz  "gtk-quit"
    .equ    GDK_KEY_Q_LOWER, 0x71
    .equ    GDK_CONTROL_MASK, 4
    .equ    GTK_ACCEL_VISIBLE, 1
    .equ    GTK_ORIENTATION_VERTICAL, 1
.Lpath:
    .asciz  "../gtk3/resources/pictures/logo.png"

    .section .text

# Macro:        stock_item
# Input:        Stock ID label, r14 = submenu, r15 = accelerator group.
# Output:       Append the new item and keep its pointer in rbx.
# Clobbers:     Volatile registers and flags.
    .macro stock_item id
    leaq    \id(%rip), %rdi
    movq    %r15, %rsi
    call    gtk_image_menu_item_new_from_stock@PLT
    movq    %rax, %rbx
    movq    %r14, %rdi
    movq    %rax, %rsi
    call    gtk_menu_shell_append@PLT
    .endm

# Function:     _start
# Input:        Linux initial stack, with argc followed by the argv vector.
# Output:       Exit 0 on either exit path or 1 if GTK cannot initialize.
# Clobbers:     Process registers and flags. No return. GTK owns the window
#               until destroy. Keep its pointer in callee-saved r12.
    .global _start
    .type   _start, @function
_start:
    gtk_menu_window gtk_menu_item_new_with_mnemonic
    call    gtk_accel_group_new@PLT
    movq    %rax, %r15
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_window_add_accel_group@PLT

    stock_item .Lnew
    stock_item .Lopen
    call    gtk_separator_menu_item_new@PLT
    movq    %r14, %rdi
    movq    %rax, %rsi
    call    gtk_menu_shell_append@PLT
    stock_item .Lquit

    # Associate the Quit item's activate signal with a visible Ctrl+Q.
    movq    %rbx, %rdi
    leaq    .Lactivate(%rip), %rsi
    movq    %r15, %rdx
    movl    $GDK_KEY_Q_LOWER, %ecx
    movl    $GDK_CONTROL_MASK, %r8d
    movl    $GTK_ACCEL_VISIBLE, %r9d
    call    gtk_widget_add_accelerator@PLT
    movq    %r15, %rdi                  # The window keeps the group alive
    call    g_object_unref@PLT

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
