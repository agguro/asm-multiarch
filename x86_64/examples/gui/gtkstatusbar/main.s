# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Push a message for each button click on a GtkStatusbar.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 280
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "GtkStatusbar"
.Ldestroy:
    .asciz  "destroy"

.Llang:
    .asciz  "LANG"
.Llocale:
    .asciz  "C"
.Lclicked:
    .asciz  "clicked"
.Lok:
    .asciz  "OK"
.Lapply:
    .asciz  "APPLY"
.Lcontext:
    .asciz  "click_context"
.Lformat:
    .asciz  "Button %s clicked"

    .equ    GTK_ORIENTATION_VERTICAL, 1
    .equ    CAPACITY, 256
    .section .bss
    .balign 4
.Lcontext_id:
    .skip   4
    .section .text

# Function:     _start
# Input:        Linux initial stack, with argc followed by the argv vector.
# Output:       Exit 0 after window destruction or 1 if GTK cannot initialize.
# Clobbers:     Process registers and flags. No return. GTK owns the window
#               until destroy. Keep its pointer in callee-saved r12.
    .global _start
    .type   _start, @function
_start:
    leaq    .Llang(%rip), %rdi
    leaq    .Llocale(%rip), %rsi
    movl    $1, %edx                    # Overwrite any inherited LANG
    call    setenv@PLT
    testl   %eax, %eax
    jnz     .Lunavailable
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

    movl    $GTK_ORIENTATION_VERTICAL, %edi
    movl    $2, %esi
    call    gtk_box_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT

    # Expand only the button area to keep the bar at the bottom.
    call    gtk_fixed_new@PLT
    movq    %rax, %r14
    movq    %r13, %rdi
    movq    %rax, %rsi
    movl    $1, %edx
    movl    $1, %ecx
    movl    $1, %r8d
    call    gtk_box_pack_start@PLT

    call    gtk_statusbar_new@PLT
    movq    %rax, %r15
    movq    %rax, %rdi
    leaq    .Lcontext(%rip), %rsi
    call    gtk_statusbar_get_context_id@PLT
    movl    %eax, .Lcontext_id(%rip)
    movq    %r13, %rdi
    movq    %r15, %rsi
    xorl    %edx, %edx
    movl    $1, %ecx
    movl    $1, %r8d
    call    gtk_box_pack_start@PLT

    leaq    .Lok(%rip), %rdi
    movl    $50, %esi
    call    .Ladd_button
    leaq    .Lapply(%rip), %rdi
    movl    $150, %esi
    call    .Ladd_button
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Ladd_button
# Input:        rdi = caption, esi = x, r14 = GtkFixed, r15 = status bar.
# Output:       Install button at (x, 50) and connect its clicked signal.
# Clobbers:     Volatile registers and flags.
    .type   .Ladd_button, @function
.Ladd_button:
    pushq   %rbx
    movl    %esi, %ebx
    call    gtk_button_new_with_label@PLT
    movl    %ebx, %edx
    movq    %rax, %rbx
    movq    %r14, %rdi
    movq    %rax, %rsi
    movl    $50, %ecx
    call    gtk_fixed_put@PLT
    movq    %rbx, %rdi
    leaq    .Lclicked(%rip), %rsi
    leaq    .Lpressed(%rip), %rdx
    movq    %r15, %rcx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    popq    %rbx
    jmp     g_signal_connect_data@PLT
    .size   .Ladd_button, .-.Ladd_button

# Function:     .Lpressed
# Input:        rdi = GtkButton, rsi = status bar passed as user data.
# Output:       Push a copy of the message under the shared click context.
# Clobbers:     Volatile registers and flags.
    .type   .Lpressed, @function
.Lpressed:
    pushq   %rbx
    movq    %rsi, %rbx                  # clicked has no extra signal arguments
    subq    $CAPACITY, %rsp             # Separate aligned buffer per invocation
    call    gtk_button_get_label@PLT
    movq    %rax, %rcx
    movq    %rsp, %rdi
    movl    $CAPACITY, %esi
    leaq    .Lformat(%rip), %rdx
    xorl    %eax, %eax                  # No vector arguments to snprintf
    call    snprintf@PLT
    cmpl    $CAPACITY, %eax
    jae     .Ldone                      # Reject negative or truncated results
    movq    %rbx, %rdi
    movl    .Lcontext_id(%rip), %esi
    movq    %rsp, %rdx
    call    gtk_statusbar_push@PLT
.Ldone:
    addq    $CAPACITY, %rsp
    popq    %rbx
    ret
    .size   .Lpressed, .-.Lpressed

    .section .note.GNU-stack,"",@progbits
