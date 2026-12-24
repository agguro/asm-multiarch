# =============================================================================
# Project:      asm-linux-maintenance
# File:         recursive.inc
# Description:  Parse one decimal argument and time Agguro's recursive routines.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../timed.inc"
suffix:
    .ascii  " secs\n"
    .equ    suffix_len, .-suffix

    .section .text
    .global _start
    .type   _start, @function
_start:
    cmpq    $2, (%rsp)
    jne     .Lusage
    movq    16(%rsp), %rsi
    xorl    %r12d, %r12d
    xorl    %ecx, %ecx
.Lparse:
    lodsb
    testb   %al, %al
    jz      .Lend
    incl    %ecx
    cmpl    $2, %ecx
    ja      .Lusage
    subb    $'0', %al
    cmpb    $9, %al
    ja      .Lusage
    movzbl  %al, %eax
    imull   $10, %r12d, %r12d
    addl    %eax, %r12d
    jmp     .Lparse
.Lend:
    testl   %ecx, %ecx
    jz      .Lusage
    cmpl    $limit, %r12d
    ja      .Lusage

    timestamp begin_time
    movq    %r12, %rax
    call    calculate
    movq    %rax, %r13
    timestamp end_time
    .if     prefix_len
    literal prefix
    .endif
    number  %r12
    literal separator
    number  %r13
    literal elapsed

    duration
    literal suffix
    jmp     .Lok
.Lusage:
    literal usage
.Lok:
    xorl    %edi, %edi
    jmp     .Lexit
.Lerror:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
