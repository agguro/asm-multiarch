# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Source:       x86_64/examples/gui/gtk3/timer/timer.asm
# Description:  Gate periodic GLib timeout output with a GTK checkbox.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 250
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "timer inactive"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lcheck:
    .asciz  "toggle timer"
.Lactive:
    .asciz  "timer active"
.Lmessage:
    .asciz  "timer active\n"
    .equ    INTERVAL_MS, 1000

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

    call    gtk_fixed_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT

    leaq    .Lcheck(%rip), %rdi
    call    gtk_check_button_new_with_label@PLT
    movq    %rax, %r15
    movq    %rax, %rdi
    xorl    %esi, %esi                  # Start with output disabled
    call    gtk_toggle_button_set_active@PLT
    movq    %r13, %rdi
    movq    %r15, %rsi
    movl    $130, %edx
    movl    $50, %ecx
    call    gtk_fixed_put@PLT

    movq    %r15, %rdi
    leaq    .Lclicked(%rip), %rsi
    leaq    .Ltoggle(%rip), %rdx
    movq    %r12, %rcx                  # Title changes target the window
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT

    # Install one repeating source. The main loop dispatches the first
    # tick after the interval, even when the box is initially unchecked.
    movl    $INTERVAL_MS, %edi
    leaq    .Ltick(%rip), %rsi
    movq    %r15, %rdx                  # Poll this checkbox on every tick
    call    g_timeout_add@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Ltick
# Input:        rdi = checkbox passed as timeout user data.
# Output:       Print a line if checked. Return true to keep the source.
# Clobbers:     Volatile registers and flags.
    .type   .Ltick, @function
.Ltick:
    subq    $8, %rsp
    call    gtk_toggle_button_get_active@PLT
    testl   %eax, %eax
    jz      .Lkeep
    leaq    .Lmessage(%rip), %rdi
    xorl    %eax, %eax                  # No vector arguments to g_print
    call    g_print@PLT
.Lkeep:
    movl    $1, %eax
    addq    $8, %rsp
    ret
    .size   .Ltick, .-.Ltick

# Function:     .Ltoggle
# Input:        rdi = checkbox, rsi = window.
# Output:       Apply the current state to the title immediately.
# Clobbers:     Volatile registers and flags.
    .type   .Ltoggle, @function
.Ltoggle:
    pushq   %rsi
    call    gtk_toggle_button_get_active@PLT
    popq    %rdi
    leaq    .Ltitle(%rip), %rsi
    leaq    .Lactive(%rip), %rdx
    testl   %eax, %eax
    cmovneq %rdx, %rsi
    jmp     gtk_window_set_title@PLT
    .size   .Ltoggle, .-.Ltoggle

    .section .note.GNU-stack,"",@progbits
