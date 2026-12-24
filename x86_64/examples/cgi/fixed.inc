# =============================================================================
# Project:      asm-linux-maintenance
# File:         fixed.inc
# Description:  Return the fixed CGI response defined by the including example.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    response_size, .-response
    .equ    SYS_exit, 60

    .section .text
    .global _start
    .type   _start, @function
_start:
    leaq    response(%rip), %rsi
    movl    $response_size, %edx
    movl    $1, %edi
    call    write_span
    xorl    %edi, %edi
    testq   %rax, %rax
    sets    %dil
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
