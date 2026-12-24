# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Apply a font selection with or without closing the dialog.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 500
    .equ    HEIGHT, 200
    .section .rodata
.Ltitle:
    .asciz  "Font Selection Dialog"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Ltool:
    .asciz  "gtk-select-font"
.Ltext:
    .asciz  "This is the demonstration text"
.Ldialog:
    .asciz  "Select Font"
    .equ    GTK_ORIENTATION_VERTICAL, 1
    .equ    GTK_TOOLBAR_ICONS, 0
    .equ    GTK_JUSTIFY_CENTER, 2
    .equ    GTK_RESPONSE_OK, -5
    .equ    GTK_RESPONSE_APPLY, -10
.Lapply:
    .asciz  "_Apply"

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

    movl    $GTK_ORIENTATION_VERTICAL, %edi
    xorl    %esi, %esi
    call    gtk_box_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT
    call    gtk_toolbar_new@PLT
    movq    %rax, %r14
    movq    %rax, %rdi
    movl    $GTK_TOOLBAR_ICONS, %esi
    call    gtk_toolbar_set_style@PLT
    movq    %r14, %rdi
    movl    $2, %esi
    call    gtk_container_set_border_width@PLT
    leaq    .Ltool(%rip), %rdi
    call    gtk_tool_button_new_from_stock@PLT
    movq    %rax, %r15
    movq    %r14, %rdi
    movq    %rax, %rsi
    movl    $-1, %edx
    call    gtk_toolbar_insert@PLT
    movq    %r13, %rdi
    movq    %r14, %rsi
    xorl    %edx, %edx
    xorl    %ecx, %ecx
    movl    $5, %r8d
    call    gtk_box_pack_start@PLT

    # Give the sample the remaining space without stretching its text.
    leaq    .Ltext(%rip), %rdi
    call    gtk_label_new@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    movl    $GTK_JUSTIFY_CENTER, %esi
    call    gtk_label_set_justify@PLT
    movq    %r13, %rdi
    movq    %rbx, %rsi
    movl    $1, %edx
    xorl    %ecx, %ecx
    movl    $5, %r8d
    call    gtk_box_pack_start@PLT
    movq    %r15, %rdi
    leaq    .Lclicked(%rip), %rsi
    leaq    .Lselect(%rip), %rdx
    movq    %rbx, %rcx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    movq    %r12, %rdi
    movl    $1, %esi                    # Supply the modal flag explicitly
    call    gtk_window_set_modal@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Lselect
# Input:        rdi = toolbar button, rsi = sample label.
# Output:       Apply the chosen font on Apply or OK. Only Apply loops.
# Clobbers:     Volatile registers and flags.
    .type   .Lselect, @function
.Lselect:
    pushq   %rbx
    pushq   %r12
    pushq   %r13
    movq    %rsi, %r12
    call    gtk_widget_get_toplevel@PLT
    movq    %rax, %r13
    leaq    .Ldialog(%rip), %rdi
    call    gtk_font_selection_dialog_new@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    movq    %r13, %rsi
    call    gtk_window_set_transient_for@PLT
    # Some GTK builds omit the legacy Apply action or keep it hidden.
    movq    %rbx, %rdi
    movl    $GTK_RESPONSE_APPLY, %esi
    call    gtk_dialog_get_widget_for_response@PLT
    testq   %rax, %rax
    jnz     .Lshow_apply
    movq    %rbx, %rdi
    leaq    .Lapply(%rip), %rsi
    movl    $GTK_RESPONSE_APPLY, %edx
    call    gtk_dialog_add_button@PLT
.Lshow_apply:
    movq    %rax, %rdi
    call    gtk_widget_show@PLT
.Lrun:
    movq    %rbx, %rdi
    call    gtk_dialog_run@PLT
    movl    %eax, %r13d
    cmpl    $GTK_RESPONSE_OK, %eax
    je      .Lupdate
    cmpl    $GTK_RESPONSE_APPLY, %eax
    jne     .Ldismiss
.Lupdate:
    movq    %rbx, %rdi
    movq    %r12, %rsi
    call    .Lapply_font
    cmpl    $GTK_RESPONSE_APPLY, %r13d
    je      .Lrun
.Ldismiss:
    movq    %rbx, %rdi
    call    gtk_widget_destroy@PLT
    popq    %r13
    popq    %r12
    popq    %rbx
    ret
    .size   .Lselect, .-.Lselect

# Function:     .Lapply_font
# Input:        rdi = font selection dialog, rsi = sample label.
# Output:       Refresh the label when a font is available.
# Clobbers:     Volatile registers and flags.
    .type   .Lapply_font, @function
.Lapply_font:
    pushq   %rbx
    pushq   %r12
    pushq   %r13
    movq    %rsi, %r12
    call    gtk_font_selection_dialog_get_font_name@PLT
    testq   %rax, %rax
    jz      .Ldone
    movq    %rax, %rbx
    movq    %rax, %rdi
    call    pango_font_description_from_string@PLT
    movq    %rax, %r13
    movq    %rbx, %rdi
    call    g_free@PLT
    testq   %r13, %r13
    jz      .Ldone
    movq    %r12, %rdi
    movq    %r13, %rsi
    call    gtk_widget_modify_font@PLT
    movq    %r12, %rdi
    call    gtk_widget_queue_draw@PLT
    movq    %r13, %rdi
    call    pango_font_description_free@PLT
.Ldone:
    popq    %r13
    popq    %r12
    popq    %rbx
    ret
    .size   .Lapply_font, .-.Lapply_font

    .section .note.GNU-stack,"",@progbits
