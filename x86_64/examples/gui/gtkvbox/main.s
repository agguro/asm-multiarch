# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Use a vertical GtkBox and a common title callback.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 230
    .equ    HEIGHT, 250
    .section .rodata
.Ltitle:
    .asciz  "GtkVBox"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lsettings:
    .asciz  "Settings"
.Laccounts:
    .asciz  "Accounts"
.Lloans:
    .asciz  "Loans"
.Lcash:
    .asciz  "Cash"
.Ldebts:
    .asciz  "Debts"

    .section .text

# Inline setup. r12 = parent window, r13 = box, r14 = new button.
    .macro pack_button label
    leaq    \label(%rip), %rdi
    call    gtk_button_new_with_label@PLT
    movq    %rax, %r14
    movq    %r13, %rdi
    movq    %rax, %rsi
    movl    $1, %edx                    # Share extra vertical space
    movl    $1, %ecx                    # Fill the allocated space
    xorl    %r8d, %r8d
    call    gtk_box_pack_start@PLT
    movq    %r14, %rdi
    leaq    .Lclicked(%rip), %rsi
    leaq    on_button_clicked(%rip), %rdx
    movq    %r12, %rcx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    .endm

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

    movq    %r12, %rdi
    movl    $5, %esi
    call    gtk_container_set_border_width@PLT
    movl    $1, %edi                    # GTK_ORIENTATION_VERTICAL
    movl    $1, %esi                    # One pixel between rows
    call    gtk_box_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT

    pack_button .Lsettings
    pack_button .Laccounts
    pack_button .Lloans
    pack_button .Lcash
    pack_button .Ldebts
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     on_button_clicked
# Input:        Borrowed button in rdi, parent window in rsi.
# Output:       Copy the clicked button's caption to the window title.
# Clobbers:     SysV volatile registers and flags. Void return.
    .type   on_button_clicked, @function
on_button_clicked:
    pushq   %rsi                        # Align call and save the parent
    call    gtk_button_get_label@PLT
    popq    %rdi
    movq    %rax, %rsi                  # Borrowed string, still owned by GTK
    jmp     gtk_window_set_title@PLT
    .size   on_button_clicked, .-on_button_clicked

    .section .note.GNU-stack,"",@progbits
