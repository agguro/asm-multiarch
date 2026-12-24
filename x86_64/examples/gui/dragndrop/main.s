# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Drag an undecorated window with the left mouse button.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 230
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "Drag and Drop"
.Ldestroy:
    .asciz  "destroy"

.Lpress:
    .asciz  "button-press-event"

    .equ    GDK_BUTTON_PRESS_MASK, 1 << 8
    .equ    GDK_BUTTON_PRESS, 4
    .equ    LEFT_BUTTON, 1

    # GdkEventButton on AMD64. The pointer fields are eight-byte aligned.
    .equ    EVENT_TYPE, 0
    .equ    EVENT_TIME, 20
    .equ    EVENT_BUTTON, 52
    .equ    EVENT_ROOT_X, 64
    .equ    EVENT_ROOT_Y, 72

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

    # An empty title bar and no decorations leave the whole surface
    # available to receive the initiating button press.
    call    gtk_grid_new@PLT
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_window_set_titlebar@PLT
    movq    %r12, %rdi
    xorl    %esi, %esi
    call    gtk_window_set_decorated@PLT
    movq    %r12, %rdi
    movl    $GDK_BUTTON_PRESS_MASK, %esi
    call    gtk_widget_add_events@PLT
    movq    %r12, %rdi
    leaq    .Lpress(%rip), %rsi
    leaq    .Ldrag(%rip), %rdx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Ldrag
# Input:        rdi = widget, rsi = borrowed GdkEventButton.
# Output:       Request a move only on a single left press. Consume all
#               button presses by returning true as in the original.
# Clobbers:     Volatile registers and flags.
    .type   .Ldrag, @function
.Ldrag:
    cmpl    $GDK_BUTTON_PRESS, EVENT_TYPE(%rsi)
    jne     .Lhandled
    cmpl    $LEFT_BUTTON, EVENT_BUTTON(%rsi)
    jne     .Lhandled
    pushq   %rbx
    movq    %rsi, %rbx
    call    gtk_widget_get_toplevel@PLT
    movq    %rax, %rdi
    movl    EVENT_BUTTON(%rbx), %esi
    # GTK expects integer screen coordinates and the original timestamp.
    cvttsd2sil EVENT_ROOT_X(%rbx), %edx
    cvttsd2sil EVENT_ROOT_Y(%rbx), %ecx
    movl    EVENT_TIME(%rbx), %r8d
    call    gtk_window_begin_move_drag@PLT
    popq    %rbx
.Lhandled:
    movl    $1, %eax
    ret
    .size   .Ldrag, .-.Ldrag

    .section .note.GNU-stack,"",@progbits
