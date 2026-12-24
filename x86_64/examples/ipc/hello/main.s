# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Print the greeting used by the first execve example.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60
    .section .rodata
message:
    .ascii  "Hello world!\n"
    .equ    length, .-message

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $1, %edi
    leaq    message(%rip), %rsi
    movl    $length, %edx
    call    write_span
    xorl    %edi, %edi
    testq   %rax, %rax
    sets    %dil
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
