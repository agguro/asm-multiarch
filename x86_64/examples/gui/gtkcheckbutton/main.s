# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Toggle a window title with an initially active check button.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 500
    .equ    HEIGHT, 300
    .section .rodata
.Ltitle:
    .asciz  "GtkCheckButton"
.Ldestroy:
    .asciz  "destroy"

.Lcaption:
    .asciz  "Show title"
.Lempty:
    .asciz  ""
.Lclicked:
    .asciz  "clicked"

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

    # The window owns the fixed container, which in turn owns the button.
    call    gtk_fixed_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT
    leaq    .Lcaption(%rip), %rdi
    call    gtk_check_button_new_with_label@PLT
    movq    %rax, %r14
    movq    %rax, %rdi
    movl    $1, %esi
    call    gtk_toggle_button_set_active@PLT
    movq    %r14, %rdi
    movl    $1, %esi
    call    gtk_widget_set_can_focus@PLT

    # Start with a visible title before installing the click handler.
    movq    %r14, %rdi
    leaq    .Lclicked(%rip), %rsi
    leaq    toggle_title(%rip), %rdx
    movq    %r12, %rcx                  # Borrow the parent for this signal
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    movq    %r13, %rdi
    movq    %r14, %rsi
    movl    $50, %edx                   # Place the button at (50, 50)
    movl    $50, %ecx
    call    gtk_fixed_put@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     toggle_title
# Input:        Borrowed GtkCheckButton in rdi, parent window in rsi.
# Output:       Apply the title for the current checked state. Void return.
# Clobbers:     SysV volatile registers and flags.
    .type   toggle_title, @function
toggle_title:
    pushq   %rsi                        # Save the parent and align the call
    call    gtk_toggle_button_get_active@PLT
    popq    %rdi
    leaq    .Ltitle(%rip), %rsi
    testl   %eax, %eax
    jnz     .Lset_title
    leaq    .Lempty(%rip), %rsi
.Lset_title:
    jmp     gtk_window_set_title@PLT
    .size   toggle_title, .-toggle_title

    .section .note.GNU-stack,"",@progbits
