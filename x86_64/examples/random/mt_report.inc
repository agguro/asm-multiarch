# =============================================================================
# Project:      asm-linux-maintenance
# File:         mt_report.inc
# Description:  Agguro (2013), timed Mersenne Twister output in ten columns.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Source:       http://www.math.sci.hiroshima-u.ac.jp/~m-mat/MT/emt.html
# =============================================================================

    .equ    samples, 1000000
    .ifdef  wide
    .equ    width, 20
    .equ    word_bytes, 8
    .else
    .equ    width, 12
    .equ    word_bytes, 4
    .endif
    .equ    columns, 10

    .include "../../math/timed.inc"
title:
    .ifdef  wide
    .ascii  "Implementation of the 64 bits Mersenne Twister.\nby Agguro - Adapted\n"
    .else
    .ascii  "Implementation of the 32 bits Mersenne Twister.\nby Agguro - 2013\n"
    .endif
    .equ    title_len, .-title
elapsed:
    .ascii  "\nExecution time to generate and store 1000000 integers: "
    .equ    elapsed_len, .-elapsed
suffix:
    .ascii  "s\n"
    .equ    suffix_len, .-suffix

    .section .bss
    .balign 8
state:
    .skip   word_bytes*state_size
values:
    .skip   word_bytes*samples
index:
    .skip   8
row:
    .skip   (width+1)*columns

    .section .text
    .global _start
    .type   _start, @function
_start:
    literal title
    .ifdef  fixture
    movl    $5489, %edi
    .else
    timestamp begin_time
    .ifdef  wide
    movq    begin_time+TS_seconds(%rip), %rdi
    imulq   begin_time+TS_nanoseconds(%rip), %rdi
    .else
    movl    begin_time+TS_seconds(%rip), %edi
    imull   begin_time+TS_nanoseconds(%rip), %edi
    .endif
    .endif
    call    Initialize

    timestamp begin_time
    leaq    values(%rip), %r12
    movl    $samples, %ebx
.Ldraw:
    call    ExtractNumber
    .ifdef  wide
    movq    %rax, (%r12)
    .else
    movl    %eax, (%r12)
    .endif
    addq    $word_bytes, %r12
    decl    %ebx
    jnz     .Ldraw
    timestamp end_time

    leaq    values(%rip), %r12
    movl    $samples/columns, %ebx
.Lrow:
    leaq    row(%rip), %r13
    movl    $columns, %r14d
.Lfield:
    .ifdef  wide
    movq    (%r12), %rax
    .else
    movl    (%r12), %eax
    .endif
    addq    $word_bytes, %r12
    call    ConvertToDecimal
    movq    %r13, %rdi
    movl    $width, %ecx
    subq    %rdx, %rcx
    movb    $' ', %al
    rep stosb
    movq    %rdx, %rcx
    rep movsb
    movb    $',', (%rdi)
    leaq    1(%rdi), %r13
    decl    %r14d
    jnz     .Lfield
    movb    $10, (%rdi)
    leaq    row(%rip), %rsi
    movl    $(width+1)*columns, %edx
    output
    decl    %ebx
    jnz     .Lrow
    literal elapsed
    duration
    literal suffix
    xorl    %edi, %edi
    jmp     .Lexit
.Lerror:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start
