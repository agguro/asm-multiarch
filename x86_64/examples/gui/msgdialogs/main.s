# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Present four message types from a table of buttons.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 220
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "Message dialogs"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Linfo:
    .asciz  "Info"
.Linformation:
    .asciz  "Information"
.Lwarning:
    .asciz  "Warning"
.Lquestion:
    .asciz  "Question"
.Lerror:
    .asciz  "Error"
.Ldownload:
    .asciz  "Download completed"
.Loperation:
    .asciz  "Unallowed operation"
.Lconfirm:
    .asciz  "Are you sure to quit?"
.Lloading:
    .asciz  "Error loading file"
.Lformat:
    .asciz  "%s"

    .equ    GTK_FILL, 4
    .equ    GTK_DIALOG_DESTROY_WITH_PARENT, 2
    .equ    GTK_BUTTONS_OK, 1
    .equ    GTK_BUTTONS_YES_NO, 4
    .equ    GTK_MESSAGE_INFO, 0
    .equ    GTK_MESSAGE_WARNING, 1
    .equ    GTK_MESSAGE_QUESTION, 2
    .equ    GTK_MESSAGE_ERROR, 3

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

    movl    $2, %edi
    movl    $2, %esi
    movl    $1, %edx                    # Equal cell dimensions
    call    gtk_table_new@PLT
    movq    %rax, %r13
    movq    %rax, %rdi
    movl    $2, %esi
    call    gtk_table_set_row_spacings@PLT
    movq    %r13, %rdi
    movl    $2, %esi
    call    gtk_table_set_col_spacings@PLT

# Macro:        attach_button
# Input:        Caption, column, row, callback, r12 = parent, r13 = table.
# Output:       Attach a single-cell button and connect its clicked signal.
# Clobbers:     rbx, volatile registers and flags.
    .macro attach_button caption, col, row, callback
    leaq    \caption(%rip), %rdi
    call    gtk_button_new_with_label@PLT
    movq    %rax, %rbx
    movq    %r13, %rdi
    movq    %rax, %rsi
    movl    $\col, %edx
    leal    1(%rdx), %ecx
    movl    $\row, %r8d
    leal    1(%r8), %r9d
    # Arguments ten through seven in reverse order, keeping alignment.
    pushq   $3                          # Vertical padding
    pushq   $3                          # Horizontal padding
    pushq   $GTK_FILL
    pushq   $GTK_FILL
    call    gtk_table_attach@PLT
    addq    $32, %rsp
    movq    %rbx, %rdi
    leaq    .Lclicked(%rip), %rsi
    leaq    \callback(%rip), %rdx
    movq    %r12, %rcx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    .endm

    attach_button .Linfo, 0, 0, .Lshow_info
    attach_button .Lwarning, 1, 0, .Lshow_warning
    attach_button .Lquestion, 0, 1, .Lshow_question
    attach_button .Lerror, 1, 1, .Lshow_error
    movq    %r12, %rdi
    movq    %r13, %rsi
    call    gtk_container_add@PLT
    movq    %r12, %rdi
    movl    $15, %esi
    call    gtk_container_set_border_width@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Macro:        dialog_callback
# Input:        Generate a clicked callback taking rdi = button, rsi = parent.
# Output:       Run the dialog, discard the response and destroy the dialog.
# Clobbers:     Volatile registers and flags.
    .macro dialog_callback name, title, kind, buttons, message
    .type   \name, @function
    \name:
    pushq   %rbx
    movq    %rsi, %rdi
    movl    $GTK_DIALOG_DESTROY_WITH_PARENT, %esi
    movl    $\kind, %edx
    movl    $\buttons, %ecx
    leaq    .Lformat(%rip), %r8
    leaq    \message(%rip), %r9
    xorl    %eax, %eax                  # No vector arguments
    call    gtk_message_dialog_new@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    leaq    \title(%rip), %rsi
    call    gtk_window_set_title@PLT
    movq    %rbx, %rdi
    call    gtk_dialog_run@PLT
    movq    %rbx, %rdi
    popq    %rbx
    jmp     gtk_widget_destroy@PLT
    .size   \name, .-\name
    .endm

    dialog_callback .Lshow_info, .Linformation, GTK_MESSAGE_INFO, GTK_BUTTONS_OK, .Ldownload
    dialog_callback .Lshow_warning, .Lwarning, GTK_MESSAGE_WARNING, GTK_BUTTONS_OK, .Loperation
    dialog_callback .Lshow_question, .Lquestion, GTK_MESSAGE_QUESTION, GTK_BUTTONS_YES_NO, .Lconfirm
    dialog_callback .Lshow_error, .Lerror, GTK_MESSAGE_ERROR, GTK_BUTTONS_OK, .Lloading

    .section .note.GNU-stack,"",@progbits
