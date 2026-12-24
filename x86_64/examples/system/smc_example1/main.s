# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Relocate a fixed greeting and change its message and length.
# Author:       Karsten Scheibler, 2004-AUG-09. AMD64 by agguro, 2023-OCT-21.
# Architecture: x86_64 | Linux process entry | AT&T Syntax
# =============================================================================
# Source: https://asm.sourceforge.net/articles/smc.html

    .include "../page.inc"
    .section .rodata
first:
    .ascii  "Hello World!\n"
    .equ    first_len, .-first
second:
    .ascii  "This code was modified!\n"
    .equ    second_len, .-second
failure:
    .ascii  "syscall mprotect error\n"
    .equ    failure_len, .-failure

    .section .text
    .global _start
    .type   _start, @function
_start:
example:
    leaq    first(%rip), %rsi
after_address:
    movl    $first_len, %edx
after_size:
    movl    $1, %eax
    movl    $1, %edi
    syscall
    .equ    example_len, .-example
    copy_text
    movb    return_byte(%rip), %al
    stosb                               # Append a RET after the copied write.
    leaq    second(%rip), %rax
    leaq    page+(after_address-example)(%rip), %rcx
    subq    %rcx, %rax                  # New displacement relative to the copied LEA.
    movl    %eax, -4(%rcx)
    movl    $second_len, page+(after_size-example)-4(%rip)
    seal
    leaq    page(%rip), %rax
    call    *%rax
    finish
    .size   _start, .-_start
return_byte:
    ret

    .section .note.GNU-stack,"",@progbits
