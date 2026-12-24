# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Derived From: ZetCode GTK3 Examples
# Description:  Load an icon from a file and keep the window usable on failure.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 230
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "window with application icon"
.Lclass:
    .asciz  "applicationicon"
.Ldefault:
    .asciz  "../gtk3/resources/pictures/logo.png"
.Lwarning:
    .asciz  "%s not found or failed to load as icon.\n"
.Ldestroy:
    .asciz  "destroy"

    .section .text

# Function:     _start
# Input:        Linux initial stack with optional icon path after GTK options.
# Output:       Exit 0 after window destruction or 1 if GTK cannot initialize.
# Clobbers:     Process registers and flags. No return. GTK owns the window
#               until destroy. Keep its pointer in callee-saved r12.
    .global _start
    .type   _start, @function
_start:
    gtk_start
    # GTK can consume options and replace argv. Read its updated slots.
    leaq    .Ldefault(%rip), %r13
    cmpl    $2, (%rsp)
    jl      .Lready
    movq    8(%rsp), %rax
    movq    8(%rax), %r13
.Lready:
    leaq    .Lclass(%rip), %rdi
    call    g_set_prgname@PLT
    movl    $GTK_WINDOW_TOPLEVEL, %edi
    call    gtk_window_new@PLT
    movq    %rax, %r12
    movq    %rax, %rdi
    leaq    .Lclass(%rip), %rsi
    movq    %rsi, %rdx
    call    gtk_window_set_wmclass@PLT
    movq    %r12, %rdi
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
    movq    %r13, %rsi
    movq    $0, (%rsp)                  # Reuse argc slot for a NULL GError *
    movq    %rsp, %rdx                  # Capture failures without a GTK warning
    call    gtk_window_set_icon_from_file@PLT
    testl   %eax, %eax
    jnz     .Lshow
    movq    %rsp, %rdi
    call    g_clear_error@PLT
    leaq    .Lwarning(%rip), %rdi
    movq    %r13, %rsi
    xorl    %eax, %eax                  # No vector arguments to printf
    call    printf@PLT
.Lshow:
    gtk_run_window
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
