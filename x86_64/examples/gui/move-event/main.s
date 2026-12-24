# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Report configure event geometry in the window title.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 500
    .equ    HEIGHT, 300
    .section .rodata
.Ltitle:
    .asciz  "Simple"
.Ldestroy:
    .asciz  "destroy"

.Lconfigure:
    .asciz  "configure-event"
.Lformat:
    .asciz  "left: %d, top: %d, width: %d, height: %d"

    .equ    GDK_EXPOSURE_MASK, 1 << 1
    .equ    GDK_STRUCTURE_MASK, 1 << 15
    .equ    CAPACITY, 128

    # GdkEventConfigure on AMD64 begins with type, padding, window
    # pointer, a one-byte send_event flag and three bytes of padding.
    .equ    EVENT_X, 20
    .equ    EVENT_Y, 24
    .equ    EVENT_WIDTH, 28
    .equ    EVENT_HEIGHT, 32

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
    movl    $(GDK_EXPOSURE_MASK|GDK_STRUCTURE_MASK), %esi
    call    gtk_widget_add_events@PLT
    movq    %r12, %rdi
    leaq    .Lconfigure(%rip), %rsi
    leaq    .Lgeometry(%rip), %rdx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Lgeometry
# Input:        rdi = window, rsi = GdkEventConfigure pointer.
# Output:       Update the title and return false for normal propagation.
# Clobbers:     Volatile registers and flags.
    .type   .Lgeometry, @function
.Lgeometry:
    pushq   %rbx
    movq    %rdi, %rbx
    subq    $(CAPACITY+16), %rsp
    # snprintf has seven integer arguments here. Pass height in the
    # first stack slot and leave eight bytes of padding before the text.
    movl    EVENT_HEIGHT(%rsi), %eax
    movq    %rax, (%rsp)
    movl    EVENT_WIDTH(%rsi), %r9d
    movl    EVENT_Y(%rsi), %r8d
    movl    EVENT_X(%rsi), %ecx
    leaq    .Lformat(%rip), %rdx
    movl    $CAPACITY, %esi
    leaq    16(%rsp), %rdi
    xorl    %eax, %eax                  # No vector arguments
    call    snprintf@PLT
    cmpl    $CAPACITY, %eax
    jae     .Ldone
    movq    %rbx, %rdi
    leaq    16(%rsp), %rsi
    call    gtk_window_set_title@PLT
.Ldone:
    xorl    %eax, %eax
    addq    $(CAPACITY+16), %rsp
    popq    %rbx
    ret
    .size   .Lgeometry, .-.Lgeometry

    .section .note.GNU-stack,"",@progbits
