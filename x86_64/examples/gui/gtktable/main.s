# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Convert a linear index into GtkTable attachment coordinates
#               for a four-by-four calculator keypad layout.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    SIDE, 4
    .section .rodata
.Ltitle:
    .asciz  "GtkTable"
.Ldestroy:
    .asciz  "destroy"
.Llang:
    .asciz  "LANG"
.Llocale:
    .asciz  "C"
.Lvalues:
    .ascii  "789/456*123-0.=+"
    .equ    BUTTONS, .-.Lvalues
    .section .bss
.Lcaption:
    .skip   2                           # One character and a permanent NUL

    .section .text

# Function:     _start
# Input:        Linux initial stack. Set LANG=C in this process before GTK.
# Output:       Exit 0 after window destruction or 1 on initialization failure.
# Clobbers:     Process registers and flags. No return. r12 = window, r13 =
#               table, r14 = captions, rbx = index across GTK calls.
    .global _start
    .type   _start, @function
_start:
    leaq    .Llang(%rip), %rdi
    leaq    .Llocale(%rip), %rsi
    movl    $1, %edx                    # Overwrite any inherited LANG
    call    setenv@PLT
    testl   %eax, %eax
    jnz     .Lunavailable
    gtk_start
    movl    $GTK_WINDOW_TOPLEVEL, %edi
    call    gtk_window_new@PLT
    movq    %rax, %r12
    movq    %rax, %rdi
    leaq    .Ltitle(%rip), %rsi
    call    gtk_window_set_title@PLT
    movq    %r12, %rdi
    movl    $250, %esi
    movl    $180, %edx
    call    gtk_window_set_default_size@PLT
    movq    %r12, %rdi
    movl    $5, %esi
    call    gtk_container_set_border_width@PLT

    movl    $SIDE, %edi
    movl    $SIDE, %esi
    movl    $1, %edx                    # Equal cell dimensions
    call    gtk_table_new@PLT
    movq    %rax, %r13
    movq    %rax, %rdi
    movl    $2, %esi
    call    gtk_table_set_row_spacings@PLT
    movq    %r13, %rdi
    movl    $2, %esi
    call    gtk_table_set_col_spacings@PLT

    leaq    .Lvalues(%rip), %r14
    xorl    %ebx, %ebx
.Lbutton:
    movb    (%r14, %rbx), %al
    movb    %al, .Lcaption(%rip)
    leaq    .Lcaption(%rip), %rdi
    call    gtk_button_new_with_label@PLT
    movq    %rax, %rsi                  # GTK copied the caption
    movq    %rbx, %rax
    xorl    %edx, %edx
    movl    $SIDE, %ecx
    divq    %rcx                        # Quotient = row, remainder = column

    # Six arguments fit the integer argument registers. The right edge
    # and bottom edge lie just beyond this button's single cell.
    movq    %r13, %rdi
    leal    1(%rdx), %ecx
    movl    %eax, %r8d
    leal    1(%rax), %r9d
    call    gtk_table_attach_defaults@PLT
    incq    %rbx
    cmpq    $BUTTONS, %rbx
    jb      .Lbutton

    movq    %r12, %rdi
    movq    %r13, %rsi
    call    gtk_container_add@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
