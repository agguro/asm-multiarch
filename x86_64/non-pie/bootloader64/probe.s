# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Exercise only the screen writer on a Linux stack buffer.
# Architecture: x86-64 Linux | AT&T Syntax
# =============================================================================

    .section .text
    .global _start
_start:
    subq    $4000, %rsp
    movq    %rsp, %rdi
    cld
    .include "screen.inc"
    movl    $1, %eax
    movl    $1, %edi
    movq    %rsp, %rsi
    movl    $4000, %edx
    syscall
    movl    $60, %eax
    xorl    %edi, %edi
    syscall
    .section .note.GNU-stack,"",@progbits
