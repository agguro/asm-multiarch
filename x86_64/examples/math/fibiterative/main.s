# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Iterative Fibonacci by Agguro (2013), through 128-bit overflow.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../timed.inc"
title:
    .ifdef  short_name
    .ascii  "Fibonaccinumbers - by Agguro - 2013\n"
    .else
    .ascii  "Fibonacci numbers (iteration) - by Agguro - 2013\n"
    .endif
    .equ    title_len, .-title
separator:
    .ascii  " : "
    .equ    separator_len, .-separator
newline:
    .ascii  "\n"
    .equ    newline_len, .-newline
count:
    .ascii  "Number of calculations: "
    .equ    count_len, .-count
elapsed:
    .ascii  "\nExecution time : "
    .equ    elapsed_len, .-elapsed
suffix:
    .ascii  "s\n"
    .equ    suffix_len, .-suffix

    .section .text
    .global _start
    .type   _start, @function
_start:
    literal title
    timestamp begin_time
    xorl    %ebx, %ebx                  # Index
    xorl    %r12d, %r12d                # Current term in r13:r12
    xorl    %r13d, %r13d
    movl    $1, %r14d                   # Seed F(-1) so the first sum is F(1)
    xorl    %r15d, %r15d
.Lterm:
    number  %rbx
    literal separator
    movq    %r12, %rax
    movq    %r13, %rdx
    leaq    digits_end(%rip), %rdi
    call    Bits128ToDecimal
    output
    literal newline
    incq    %rbx
    xchgq   %r12, %r14                  # Move current term into previous
    xchgq   %r13, %r15
    addq    %r14, %r12
    adcq    %r15, %r13
    jnc     .Lterm                      # Discard the first overflowing sum
    timestamp end_time
report:
    literal count
    number  %rbx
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

    .section .note.GNU-stack,"",@progbits
