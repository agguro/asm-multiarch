# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       agguro
# Date:         17 April 2021
# Description:  Probe stdin with TCGETS. For terminals, walk envp looking for
#               the historical TERM=linux prefix. Otherwise show a GTK window.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# agguro (c), 17 april 2021
# =============================================================================

    .equ    SYS_IOCTL, 16
    .equ    TCGETS, 0x5401
    .equ    EINTR, 4
    .equ    GTK_WINDOW_TOPLEVEL, 0

    .section .bss
    .balign 4
.Ltermios:
    .skip   36                          # AMD64 kernel termios, including c_cc

    .section .rodata
.Lprefix:
    .ascii  "TERM=linux"
    .equ    PREFIX_LEN, .-.Lprefix
.Lconsole:
    .ascii  "isatty from a 'real' terminal\n"
    .equ    CONSOLE_LEN, .-.Lconsole
.Ldesktop:
    .ascii  "isatty from a terminal session on X-server\n"
    .equ    DESKTOP_LEN, .-.Ldesktop
.Ltitle:
    .asciz  "isatty from GUI"
.Ldestroy:
    .asciz  "destroy"

    .section .text

# Function:     _start
# Input:        Initial Linux stack, stdin and environment.
# Output:       Exit 0 after writing the classification or closing the window.
#               Exit 1 for failed writes or an unavailable display.
# Clobbers:     Process registers and flags. No return. Keep entry alignment
#               for all SysV calls. GTK preserves the window pointer in r12.
    .global _start
    .type   _start, @function
_start:
.Lprobe:
    movl    $SYS_IOCTL, %eax
    xorl    %edi, %edi
    movl    $TCGETS, %esi
    leaq    .Ltermios(%rip), %rdx
    syscall
    cmpq    $-EINTR, %rax
    je      .Lprobe
    testq   %rax, %rax
    js      .Lgui

    movq    (%rsp), %rax
    leaq    16(%rsp, %rax, 8), %rdx     # Skip argc, argv and its NULL
.Lscan:
    movq    (%rdx), %rdi
    testq   %rdi, %rdi
    jz      .Lother
    addq    $8, %rdx
    leaq    .Lprefix(%rip), %rsi
    movl    $PREFIX_LEN, %ecx
    repe cmpsb                          # Stop at first mismatch, including NUL
    jne     .Lscan
    leaq    .Lconsole(%rip), %rsi
    movl    $CONSOLE_LEN, %edx
    jmp     .Lprint
.Lother:
    leaq    .Ldesktop(%rip), %rsi
    movl    $DESKTOP_LEN, %edx
.Lprint:
    movl    $1, %edi
    call    write_span
    xorl    %edi, %edi
    testq   %rax, %rax
    sets    %dil
    call    exit@PLT

.Lgui:
    xorl    %edi, %edi
    xorl    %esi, %esi
    call    gtk_init_check@PLT
    testl   %eax, %eax
    jz      .Lunavailable
    movl    $GTK_WINDOW_TOPLEVEL, %edi
    call    gtk_window_new@PLT
    movq    %rax, %r12
    movq    %rax, %rdi
    leaq    .Ltitle(%rip), %rsi
    call    gtk_window_set_title@PLT

    # g_signal_connect is a C macro. Pass all six arguments directly.
    movq    %r12, %rdi
    leaq    .Ldestroy(%rip), %rsi
    movq    gtk_main_quit@GOTPCREL(%rip), %rdx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    movq    %r12, %rdi
    call    gtk_widget_show@PLT
    call    gtk_main@PLT
    xorl    %edi, %edi
    call    exit@PLT
.Lunavailable:
    movl    $1, %edi
    call    exit@PLT
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
