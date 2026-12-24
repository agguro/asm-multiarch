# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Place three buttons in a GtkFixed container.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 290
    .equ    HEIGHT, 200
    .section .rodata
.Ltitle:
    .asciz  "gtkfixed"
.Ldestroy:
    .asciz  "destroy"

.Lfirst:
    .asciz  "button1"
.Lsecond:
    .asciz  "button2"
.Lthird:
    .asciz  "button3"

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

    # These are upper-left offsets in container coordinates. Keep the
    # original insertion order even though button2 is closest to the origin.
    leaq    .Lfirst(%rip), %rdi
    movl    $150, %esi
    movl    $50, %edx
    call    .Lplace
    leaq    .Lsecond(%rip), %rdi
    movl    $15, %esi
    movl    $15, %edx
    call    .Lplace
    leaq    .Lthird(%rip), %rdi
    movl    $100, %esi
    movl    $100, %edx
    call    .Lplace
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Lplace
# Input:        Private ABI. r13 = GtkFixed, rdi = label, esi/edx = x/y pixels.
# Output:       Add one button to the container, which owns it. Void return.
# Clobbers:     SysV volatile registers and flags.
    .type   .Lplace, @function
.Lplace:
    pushq   %rbx
    pushq   %rsi
    pushq   %rdx
    call    gtk_button_new_with_label@PLT
    movq    %rax, %rbx
    movq    %r13, %rdi
    movq    %rax, %rsi
    popq    %rcx
    popq    %rdx
    call    gtk_fixed_put@PLT
    movq    %rbx, %rdi
    movl    $80, %esi
    movl    $35, %edx
    popq    %rbx
    jmp     gtk_widget_set_size_request@PLT
    .size   .Lplace, .-.Lplace

    .section .note.GNU-stack,"",@progbits
