# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Copy a fixed write sequence and jump back through R15.
# Author:       Based on the CasseroleBoi example cited in the NASM source.
# Architecture: x86_64 | Linux process entry | AT&T Syntax
# =============================================================================
# https://stackoverflow.com/questions/4812869/how-to-write-self-modifying-code-in-x86-assembly

    .include "../page.inc"
    .section .rodata
success:
    .ascii  "mprotect output value 0.\n"
    .equ    success_len, .-success
failure:
    .ascii  "mprotect failure.\n"
    .equ    failure_len, .-failure
message:
    .ascii  "copied code executed!\n"
    .equ    message_len, .-message

    .section .text
    .global _start
    .type   _start, @function
_start:
    copy_text
    seal
    movl    $1, %eax
    movl    $1, %edi
    leaq    success(%rip), %rsi
    movl    $success_len, %edx
    syscall
    leaq    back(%rip), %r15
    leaq    message(%rip), %rsi         # Resolve before changing instruction location.
    leaq    page(%rip), %rax
    jmp     *%rax
back:
    finish
    .size   _start, .-_start

# This block has no relative references to addresses outside the copy.
example:
    movl    $1, %eax
    movl    $1, %edi
    movl    $message_len, %edx
    syscall
    jmp     *%r15
    .equ    example_len, .-example

    .section .note.GNU-stack,"",@progbits
