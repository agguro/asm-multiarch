# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Reflect entry edits in a live GTK 3 preview label.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 400
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "GtkEntry"
.Ldestroy:
    .asciz  "destroy"

.Lname:
    .asciz  "Name: "
.Lok:
    .asciz  "OK"
.Lpreview:
    .asciz  "(Your text will appear here)"
.Lchanged:
    .asciz  "changed"

    .equ    HORIZONTAL, 0
    .equ    VERTICAL, 1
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
    movq    %r12, %rdi
    movl    $15, %esi
    call    gtk_container_set_border_width@PLT

    # r13 owns the vertical layout pointer, r14 the row and r15 the entry.
    # The window hierarchy manages the lifetime of all packed children.
    movl    $VERTICAL, %edi
    movl    $15, %esi
    call    gtk_box_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT
    movl    $HORIZONTAL, %edi
    movl    $8, %esi
    call    gtk_box_new@PLT
    movq    %rax, %r14

    leaq    .Lname(%rip), %rdi
    call    gtk_label_new@PLT
    movq    %r14, %rdi
    movq    %rax, %rsi
    call    .Lpack

    call    gtk_entry_new@PLT
    movq    %rax, %r15
    movq    %r14, %rdi
    movq    %rax, %rsi
    movl    $1, %edx                    # Only the entry expands and fills
    movl    $1, %ecx
    xorl    %r8d, %r8d
    call    gtk_box_pack_start@PLT

    # The historical OK button is a layout example without a click handler.
    leaq    .Lok(%rip), %rdi
    call    gtk_button_new_with_label@PLT
    movq    %r14, %rdi
    movq    %rax, %rsi
    call    .Lpack
    movq    %r13, %rdi
    movq    %r14, %rsi
    call    .Lpack

    leaq    .Lpreview(%rip), %rdi
    call    gtk_label_new@PLT
    movq    %rax, %rbx
    movq    %r13, %rdi
    movq    %rax, %rsi
    xorl    %edx, %edx
    xorl    %ecx, %ecx
    movl    $10, %r8d                   # Vertical padding around the preview
    call    gtk_box_pack_start@PLT

    movq    %r15, %rdi
    leaq    .Lchanged(%rip), %rsi
    leaq    on_entry_changed(%rip), %rdx
    movq    %rbx, %rcx                  # Borrow the preview label for this signal
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Lpack
# Input:        rdi = GtkBox, rsi = new child widget.
# Output:       Pack at natural size without padding. Void return.
# Clobbers:     SysV volatile registers and flags.
    .type   .Lpack, @function
.Lpack:
    xorl    %edx, %edx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    jmp     gtk_box_pack_start@PLT
    .size   .Lpack, .-.Lpack

# Function:     on_entry_changed
# Input:        Borrowed entry and preview label in rdi and rsi.
# Output:       Copy the current text to the label. Void return.
# Clobbers:     SysV volatile registers and flags.
    .type   on_entry_changed, @function
on_entry_changed:
    pushq   %rsi                        # Save the label and align the call
    call    gtk_entry_get_text@PLT
    popq    %rdi
    movq    %rax, %rsi                  # Borrowed until the next entry change
    jmp     gtk_label_set_text@PLT
    .size   on_entry_changed, .-on_entry_changed

    .section .note.GNU-stack,"",@progbits
