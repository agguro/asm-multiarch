# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Copy a fixed i386 greeting and replace two immediate operands.
# Author:       Karsten Scheibler, 2004-AUG-09
# Architecture: i386 | Linux process entry | AT&T Syntax
# =============================================================================
# Source: https://asm.sourceforge.net/articles/smc.html

    .include "../i386.inc"
    .section .bss
    .balign 4096
page:
    .skip   4096

    .section .rodata
first:
    .ascii  "Hello World!\n"
    .equ    first_len, .-first
second:
    .ascii  "This code was modified!\n"
    .equ    second_len, .-second

    .section .text
    .global _start
    .type   _start, @function
_start:
example:
    movl    $first, %ecx
after_text:
    movl    $first_len, %edx
after_size:
    movl    $4, %eax
    movl    $1, %ebx
    int     $0x80
    .equ    copy_len, .-example
    movl    $example, %esi
    movl    $page, %edi
    movl    $copy_len, %ecx
    cld
    rep movsb
    movb    return_byte, %al
    stosb
    movl    $second, page+(after_text-example)-4
    movl    $second_len, page+(after_size-example)-4
    protect page, 5                     # Finish all edits before execution.
    movl    $page, %ebp
    call    *%ebp
    finish
return_byte:
    ret
    .size   _start, .-_start
