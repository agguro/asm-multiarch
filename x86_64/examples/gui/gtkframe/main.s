# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Compare GtkFrame shadow settings in a homogeneous GtkTable.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 500
    .equ    HEIGHT, 400
    .section .rodata
.Ltitle:
    .asciz  "GtkFrame"
.Ldestroy:
    .asciz  "destroy"

.Lin:
    .asciz  "Shadow In"
.Lout:
    .asciz  "Shadow Out"
.Letched_in:
    .asciz  "Shadow Etched In"
.Letched_out:
    .asciz  "Shadow Etched Out"

    .equ    GTK_SHADOW_OUT, 2
    .equ    GTK_SHADOW_ETCHED_IN, 3
    .equ    GTK_SHADOW_ETCHED_OUT, 4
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

    # Leave an empty cell around each edge of the inner two by two group.
    movl    $4, %edi
    movl    $4, %esi
    movl    $1, %edx                    # Equal row and column allocations
    call    gtk_table_new@PLT
    movq    %rax, %r13
    movq    %rax, %rdi
    movl    $10, %esi
    call    gtk_table_set_row_spacings@PLT
    movq    %r13, %rdi
    movl    $10, %esi
    call    gtk_table_set_col_spacings@PLT
    movq    %r12, %rdi
    movq    %r13, %rsi
    call    gtk_container_add@PLT

    # FIRST_SHADOW is 1 for the label's intended IN, or 0 to reproduce
    # the original source's NONE setting with its unchanged caption.
    leaq    .Lin(%rip), %rdi
    movl    $FIRST_SHADOW, %esi
    movl    $1, %edx
    movl    $1, %ecx
    call    .Lframe
    leaq    .Lout(%rip), %rdi
    movl    $GTK_SHADOW_OUT, %esi
    movl    $2, %edx
    movl    $1, %ecx
    call    .Lframe
    leaq    .Letched_in(%rip), %rdi
    movl    $GTK_SHADOW_ETCHED_IN, %esi
    movl    $1, %edx
    movl    $2, %ecx
    call    .Lframe
    leaq    .Letched_out(%rip), %rdi
    movl    $GTK_SHADOW_ETCHED_OUT, %esi
    movl    $2, %edx
    movl    $2, %ecx
    call    .Lframe
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Lframe
# Input:        Private ABI. r13 = table, rdi = caption, esi = shadow type,
#               edx = left column and ecx = top row, both zero-based.
# Output:       Attach one table-owned frame. Exit 1 for property mismatch.
# Clobbers:     Volatile registers and flags. Void return.
    .type   .Lframe, @function
.Lframe:
    pushq   %rbx
    pushq   %rdx
    pushq   %rcx
    subq    $16, %rsp
    movl    %esi, (%rsp)
    call    gtk_frame_new@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    movl    (%rsp), %esi
    call    gtk_frame_set_shadow_type@PLT
    # A theme may draw several styles alike. Check the actual property.
    movq    %rbx, %rdi
    call    gtk_frame_get_shadow_type@PLT
    cmpl    (%rsp), %eax
    jne     .Lunavailable
    addq    $16, %rsp
    popq    %r8                         # Top row
    popq    %rdx                        # Left column
    leal    1(%r8), %r9d                # Bottom and right are exclusive
    leal    1(%rdx), %ecx
    movq    %r13, %rdi
    movq    %rbx, %rsi
    popq    %rbx
    jmp     gtk_table_attach_defaults@PLT
    .size   .Lframe, .-.Lframe

    .section .note.GNU-stack,"",@progbits
