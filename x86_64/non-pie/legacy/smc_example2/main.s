# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Count remaining increments and replace a fixed repeat path.
# Author:       Karsten Scheibler, 2004-AUG-09
# Architecture: i386 | Linux process entry | AT&T Syntax
# =============================================================================
# Source: https://asm.sourceforge.net/articles/smc.html

    .include "../i386.inc"
    .include "../hex.inc"
    .section .bss
    .balign 4096
page:
    .skip   4096

    .section .rodata
notice:
    .ascii  "No endless loop here!\n"
    .equ    notice_len, .-notice

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $counter, %esi
    movl    $page, %edi
    movl    $counter_len, %ecx
    cld
    rep movsb
    movl    $page+(increments-counter), %edi
    movb    $0x90, %al
    movl    $4, %ecx
    rep stosb                           # Skip four of eight one-byte increments.
    protect page, 5
    movl    $page, %ebp
    call    *%ebp
    jmp     repeat_site
.Lreplace:
    protect repeat_site, 3              # This writer is on a different RX page.
    movl    $stop, %esi
    movl    $repeat_site, %edi
    movl    $stop_len, %ecx
    rep movsb
    protect repeat_site, 5
    jmp     repeat_site
    finish
    .size   _start, .-_start
counter:
    xorl    %ebx, %ebx
increments:
    .rept   8
    incl    %ebx
    .endr
    subl    $12, %esp
    call    *printer
    addl    $12, %esp
    ret
    .equ    counter_len, .-counter
stop:
    xorl    %ebx, %ebx
    movl    $1, %eax
    int     $0x80
    .equ    stop_len, .-stop

    .balign 4096
repeat_site:
    write   notice, notice_len
    jmp     .Lreplace
    .balign 4096
