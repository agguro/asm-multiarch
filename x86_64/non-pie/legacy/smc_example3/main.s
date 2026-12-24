# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Observe a ten-byte change between two counter visits.
# Author:       Karsten Scheibler, 2004-AUG-09
# Architecture: i386 | Linux process entry | AT&T Syntax
# =============================================================================
# Source: https://asm.sourceforge.net/articles/smc.html

    .include "../i386.inc"
    .include "../hex.inc"
    .section .data
next:
    .long   change

    .section .text
    .global _start
    .type   _start, @function
_start:
    jmp     counter
change:
    protect counter, 3                  # The editor lives outside the counter page.
    movl    $counter, %edi
    movb    $0x90, %al
    movl    $10, %ecx
    cld
    rep stosb                           # Skip MOV imm32 and five increments.
    movl    $done, next
    protect counter, 5
    xorl    %ebx, %ebx                  # Make the second initial value explicit.
    jmp     counter
done:
    finish
    .size   _start, .-_start

    .balign 4096
counter:
    movl    $5, %ebx
    .rept   8
    incl    %ebx
    .endr
    .if     .-counter != 13
    .error  "The fixed counter must occupy thirteen bytes"
    .endif
    call    *printer
    jmp     *next
    .balign 4096
