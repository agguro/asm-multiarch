# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Source:       x86_64/examples/gui/gtk3/windows/windows.asm
# Description:  Combine a read-only text view with a vertical sidebar.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 300
    .equ    HEIGHT, 250
    .section .rodata
.Ltitle:
    .asciz  "Windows"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lactivate:
    .asciz  "Activate"
.Lclose:
    .asciz  "Close"
.Lhelp:
    .asciz  "Help"
.Lok:
    .asciz  "OK"
    .equ    GTK_EXPAND, 1
    .equ    GTK_SHRINK, 2
    .equ    GTK_FILL, 4

    .section .text

# Macro:        attach
# Input:        r13 = table, r14 = child, cell bounds and common axis options.
# Output:       Attach the child using identical padding on both axes.
# Clobbers:     Volatile registers and flags.
    .macro attach left, right, top, bottom, pad, flags
    movq    %r13, %rdi
    movq    %r14, %rsi
    movl    $\left, %edx
    movl    $\right, %ecx
    movl    $\top, %r8d
    movl    $\bottom, %r9d
    pushq   $\pad                       # Push arguments ten to seven
    pushq   $\pad
    pushq   $\flags
    pushq   $\flags
    call    gtk_table_attach@PLT
    addq    $32, %rsp
    .endm

# Macro:        sidebar_button
# Input:        r14 = vertical box, caption and packing padding.
# Output:       Append a button and retain its address in rbx.
# Clobbers:     Volatile registers and flags.
    .macro sidebar_button caption, pad
    leaq    \caption(%rip), %rdi
    call    gtk_button_new_with_label@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    movl    $75, %esi
    movl    $28, %edx
    call    gtk_widget_set_size_request@PLT
    movq    %r14, %rdi
    movq    %rbx, %rsi
    xorl    %edx, %edx
    xorl    %ecx, %ecx
    movl    $\pad, %r8d
    call    gtk_box_pack_start@PLT
    .endm

# Function:     _start
# Input:        Linux initial stack, with argc followed by the argv vector.
# Output:       Exit 0 on Close or destruction or 1 if GTK cannot initialize.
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
    call    gtk_widget_set_size_request@PLT
    movq    %r12, %rdi
    movl    $GTK_WIN_POS_CENTER, %esi
    call    gtk_window_set_position@PLT

    movq    %r12, %rdi
    xorl    %esi, %esi
    call    gtk_window_set_resizable@PLT
    movq    %r12, %rdi
    movl    $15, %esi
    call    gtk_container_set_border_width@PLT
    movl    $8, %edi
    movl    $4, %esi
    xorl    %edx, %edx                  # Allow different column widths
    call    gtk_table_new@PLT
    movq    %rax, %r13
    movq    %rax, %rdi
    movl    $3, %esi
    call    gtk_table_set_col_spacings@PLT

    leaq    .Ltitle(%rip), %rdi
    call    gtk_label_new@PLT
    movq    %rax, %rbx
    # Four float arguments specify top-left alignment and no scaling.
    xorps   %xmm0, %xmm0
    xorps   %xmm1, %xmm1
    xorps   %xmm2, %xmm2
    xorps   %xmm3, %xmm3
    call    gtk_alignment_new@PLT
    movq    %rax, %r14
    movq    %rax, %rdi
    movq    %rbx, %rsi
    call    gtk_container_add@PLT
    attach  0, 1, 0, 1, 0, GTK_FILL

    call    gtk_text_view_new@PLT
    movq    %rax, %r14
    movq    %rax, %rdi
    xorl    %esi, %esi
    call    gtk_text_view_set_editable@PLT
    movq    %r14, %rdi
    xorl    %esi, %esi
    call    gtk_text_view_set_cursor_visible@PLT
    attach  0, 2, 1, 8, 1, (GTK_FILL|GTK_EXPAND)

    xorl    %edi, %edi
    movl    $6, %esi
    call    gtk_vbox_new@PLT
    movq    %rax, %r14
    sidebar_button .Lactivate, 0
    sidebar_button .Lclose, 0
    movq    %rbx, %r15                  # Only Close has a click callback
    sidebar_button .Lhelp, 0
    sidebar_button .Lok, 20
    attach  3, 4, 1, 8, 0, GTK_SHRINK

    movq    %r12, %rdi
    movq    %r13, %rsi
    call    gtk_container_add@PLT
    movq    %r15, %rdi
    leaq    .Lclicked(%rip), %rsi
    movq    gtk_main_quit@GOTPCREL(%rip), %rdx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
