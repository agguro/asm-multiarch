# =============================================================================
# Project:      asm-linux-maintenance
# File:         i386.inc
# Description:  Local page transitions and i386 process output for fixed examples.
# Author:       Based on Karsten Scheibler's examples, 2004-AUG-09.
# Architecture: i386 | Linux process entry | AT&T Syntax
# =============================================================================

    .macro  protect location, flags
    movl    $125, %eax
    movl    $\location, %ebx
    movl    $4096, %ecx
    movl    $\flags, %edx
    int     $0x80
    testl   %eax, %eax
    js      .Lfail
    .endm
    .macro  write text, length
    movl    $4, %eax
    movl    $1, %ebx
    movl    $\text, %ecx
    movl    $\length, %edx
    int     $0x80
    .endm
    .macro  finish
    xorl    %ebx, %ebx
    jmp     .Lexit
.Lfail:
    write   failure, failure_len
    movl    $1, %ebx
.Lexit:
    movl    $1, %eax
    int     $0x80
    .endm
    .section .rodata
failure:
    .ascii  "syscall mprotect error\n"
    .equ    failure_len, .-failure
    .section .note.GNU-stack,"",@progbits
