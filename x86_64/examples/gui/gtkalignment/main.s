# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Anchor a button row with nested GtkAlignment widgets.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 300
    .equ    HEIGHT, 250
    .section .rodata
.Ltitle:
    .asciz  "GtkAlignment"
.Ldestroy:
    .asciz  "destroy"

.Lok:
    .asciz  "OK"
.Lclose:
    .asciz  "Close"
    .balign 4
.Lone:
    .float  1.0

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

    movq    %r12, %rdi
    movl    $10, %esi
    call    gtk_container_set_border_width@PLT

    movl    $1, %edi                    # Vertical box fills the window
    xorl    %esi, %esi
    call    gtk_box_new@PLT
    movq    %rax, %r13
    xorl    %edi, %edi                   # Horizontal row, five pixels apart
    movl    $5, %esi
    call    gtk_box_new@PLT
    movq    %rax, %r14

    # SysV passes xalign, yalign, xscale and yscale as four floats.
    # Place the outer child at the bottom, stretching it only in width.
    xorps   %xmm0, %xmm0
    movss   .Lone(%rip), %xmm1
    movss   .Lone(%rip), %xmm2
    xorps   %xmm3, %xmm3
    call    gtk_alignment_new@PLT
    movq    %rax, %r15

    # Within that width place the natural-size row against the right edge.
    movss   .Lone(%rip), %xmm0
    xorps   %xmm1, %xmm1
    xorps   %xmm2, %xmm2
    xorps   %xmm3, %xmm3
    call    gtk_alignment_new@PLT
    movq    %rax, %rbx

    leaq    .Lok(%rip), %rdi
    call    .Lpack_button
    leaq    .Lclose(%rip), %rdi
    call    .Lpack_button

    movq    %rbx, %rdi
    movq    %r14, %rsi
    call    gtk_container_add@PLT
    movq    %r15, %rdi
    movq    %rbx, %rsi
    call    gtk_container_add@PLT
    movq    %r13, %rdi
    movq    %r15, %rsi
    movl    $1, %edx                    # Expand and fill the vertical box
    movl    $1, %ecx
    xorl    %r8d, %r8d
    call    gtk_box_pack_start@PLT
    movq    %r12, %rdi
    movq    %r13, %rsi
    call    gtk_container_add@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Lpack_button
# Input:        Private ABI. rdi = label, r14 = horizontal box.
# Output:       Append one box-owned button without expanding it.
# Clobbers:     SysV volatile registers and flags. Void return.
    .type   .Lpack_button, @function
.Lpack_button:
    pushq   %rbx
    call    gtk_button_new_with_label@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    movl    $70, %esi
    movl    $30, %edx
    call    gtk_widget_set_size_request@PLT
    movq    %r14, %rdi
    movq    %rbx, %rsi
    xorl    %edx, %edx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    popq    %rbx
    jmp     gtk_box_pack_start@PLT
    .size   .Lpack_button, .-.Lpack_button

    .section .note.GNU-stack,"",@progbits
